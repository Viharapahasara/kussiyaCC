import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kussiya/secrets.dart';
import 'package:kussiya/services/profile_service.dart';

typedef CommunityPost = ({
  String id,
  String authorId,
  String authorName,
  String authorUsername,
  String? authorPhotoUrl,
  String title,
  String prepTime,
  String category,
  List<String> imageUrls,
  List<String> hashtags,
  int likesCount,
  int commentsCount,
  DocumentSnapshot rawDoc,
  String steps,
  String videoUrl,
  
});

class CommunityService extends ChangeNotifier {
  CommunityService._();
  static final instance = CommunityService._();

  final _db = FirebaseFirestore.instance;
  final _posts = FirebaseFirestore.instance.collection('posts');
  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  final Set<String> likedPostIds = {};

  CommunityPost _fromDoc(DocumentSnapshot doc) {
    final d = (doc.data() as Map<String, dynamic>?) ?? {};
    return (
      id: doc.id,
      authorId: (d['authorId'] ?? '') as String,
      authorName: (d['authorName'] ?? 'Chef') as String,
      authorUsername: (d['authorUsername'] ?? '') as String,
      authorPhotoUrl: d['authorPhotoUrl'] as String?,
      title: (d['title'] ?? '') as String,
      prepTime: (d['prepTime'] ?? '') as String,
      category: (d['category'] ?? 'Other') as String,
      imageUrls: List<String>.from(d['imageUrls'] ?? const []),
      hashtags: List<String>.from(d['hashtags'] ?? const []),
      likesCount: (d['likesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (d['commentsCount'] as num?)?.toInt() ?? 0,
      rawDoc: doc,
      steps: (d['steps'] ?? '') as String,
      videoUrl: (d['videoUrl'] ?? '') as String,
    );
  }

  /// User like කරපු post IDs ටික load කරගන්නවා
  Future<void> loadLikedPosts() async {
    final uid = _uid;
    if (uid == null) return;
    final snap = await _db.collection('users').doc(uid).collection('liked_posts').get();
    likedPostIds
      ..clear()
      ..addAll(snap.docs.map((d) => d.id));
    notifyListeners();
  }

  /// Explore Feed — Firestore server එකෙන්ම sort කරලා 10 බැගින් ගන්නවා
  Future<List<CommunityPost>> fetchExplorePosts({DocumentSnapshot? lastDoc, int limit = 10}) async {
    var query = _posts.orderBy('createdAt', descending: true).limit(limit);
    if (lastDoc != null) query = query.startAfterDocument(lastDoc);
    final snap = await query.get();
    return snap.docs.map(_fromDoc).toList();
  }

  /// User Profile Posts — ඒ userId එකේ posts ටික date පිළිවෙළට ගන්නවා
  Future<List<CommunityPost>> fetchUserPosts(String userId) async {
    final snap = await _posts.where('authorId', isEqualTo: userId).limit(20).get();
    final list = snap.docs.map(_fromDoc).toList();
    list.sort((a, b) {
      final at = (a.rawDoc.data() as Map<String, dynamic>?)?['createdAt'] as Timestamp?;
      final bt = (b.rawDoc.data() as Map<String, dynamic>?)?['createdAt'] as Timestamp?;
      return (bt?.millisecondsSinceEpoch ?? 0).compareTo(at?.millisecondsSinceEpoch ?? 0);
    });
    return list;
  }

  /// Server-side Search (`searchKeywords` index එකෙන්)
Future<List<CommunityPost>> searchPosts(String text) async {
    final word = text.trim().toLowerCase().replaceAll('#', '');
    if (word.isEmpty) return fetchExplorePosts();
    final snap = await _posts.where('searchKeywords', arrayContains: word).limit(20).get();
    return snap.docs.map(_fromDoc).toList();
  }

  /// AI Categorization logic එක Cloudflare Worker server එකේ run කරනවා
  Future<({String category, List<String> keywords})> _categorizeOnServer(String title) async {
    final fallback = title.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length >= 2).toSet().toList();
    if (AppSecrets.workerUrl.isEmpty) return (category: 'Other', keywords: fallback);

    try {
      final res = await http.post(
        Uri.parse('${AppSecrets.workerUrl}/categorize'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'title': title}),
      );
      if (res.statusCode != 200) return (category: 'Other', keywords: fallback);
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (
        category: (data['category'] ?? 'Other') as String,
        keywords: List<String>.from(data['keywords'] ?? fallback),
      );
    } catch (_) {
      return (category: 'Other', keywords: fallback);
    }
  }

  /// Post create කිරීම (Max 5 photos + User #hashtags + Server AI category)
  Future<void> createPost({
    required String title,
    required String prepTime,
    required List<String> imageUrls,
    List<String> ingredients = const [],
    String steps = '',
    String videoUrl = '',
    List<String> hashtags = const [],
  }) async {
    final uid = _uid;
    if (uid == null || imageUrls.isEmpty) return;

    final profile = ProfileService.instance.profile;
    final ai = await _categorizeOnServer(title);
    final cleanTags = hashtags.map((t) => t.trim().toLowerCase().replaceAll('#', '')).where((t) => t.isNotEmpty).toList();
    final keywords = {...ai.keywords, ...cleanTags, ai.category.toLowerCase()}.toList();

    await _posts.add({
      'authorId': uid,
      'authorName': profile?.fullName.isNotEmpty == true ? profile!.fullName : 'Chef',
      'authorUsername': profile?.username ?? '',
      'authorPhotoUrl': profile?.photoUrl,
      'title': title.trim(),
      'prepTime': prepTime.trim(),
      'ingredients': ingredients,
      'steps': steps.trim(),
      'videoUrl': videoUrl.trim(),
      'hashtags': cleanTags,
      'category': ai.category,
      'imageUrls': imageUrls.take(5).toList(),
      'searchKeywords': keywords,
      'likesCount': 0,
      'commentsCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Like / Unlike — posts/{id}/likes සහ users/{uid}/liked_posts දෙකම update කරනවා
  Future<void> toggleLike(String postId) async {
    final uid = _uid;
    if (uid == null) return;

    final postRef = _posts.doc(postId);
    final postLikeRef = postRef.collection('likes').doc(uid);
    final userLikeRef = _db.collection('users').doc(uid).collection('liked_posts').doc(postId);
    final wasLiked = likedPostIds.contains(postId);

    wasLiked ? likedPostIds.remove(postId) : likedPostIds.add(postId);
    notifyListeners();

    final batch = _db.batch();
    if (wasLiked) {
      batch.delete(postLikeRef);
      batch.delete(userLikeRef);
      batch.update(postRef, {'likesCount': FieldValue.increment(-1)});
    } else {
      batch.set(postLikeRef, {'createdAt': FieldValue.serverTimestamp()});
      batch.set(userLikeRef, {'likedAt': FieldValue.serverTimestamp()});
      batch.update(postRef, {'likesCount': FieldValue.increment(1)});
    }
    await batch.commit();
  }

  Future<void> addComment(String postId, String text) async {
    final uid = _uid;
    if (uid == null || text.trim().isEmpty) return;
    final profile = ProfileService.instance.profile;

    final postRef = _posts.doc(postId);
    final batch = _db.batch();
    batch.set(postRef.collection('comments').doc(), {
      'userId': uid,
      'userName': profile?.fullName.isNotEmpty == true ? profile!.fullName : 'Chef',
      'userPhotoUrl': profile?.photoUrl,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(postRef, {'commentsCount': FieldValue.increment(1)});
    await batch.commit();
  }

  Future<void> updatePost(
    String postId, {
    required String title,
    required String prepTime,
    required String steps,
    required String videoUrl,
    required List<String> hashtags,
  }) async {
    final cleanTags = hashtags
        .map((t) => t.trim().toLowerCase().replaceAll('#', ''))
        .where((t) => t.isNotEmpty)
        .toList();
    final titleWords = title.toLowerCase().split(RegExp(r'\s+')).where((w) => w.length >= 2);
    final keywords = {...titleWords, ...cleanTags}.toList();

    await _posts.doc(postId).update({
      'title': title.trim(),
      'prepTime': prepTime.trim(),
      'steps': steps.trim(),
      'videoUrl': videoUrl.trim(),
      'hashtags': cleanTags,
      'searchKeywords': keywords,
    });
  }

  Future<void> deletePost(String postId) async {
    await _posts.doc(postId).delete();
  }

  Stream<QuerySnapshot> commentsStream(String postId) =>
      _posts.doc(postId).collection('comments').orderBy('createdAt', descending: true).snapshots();
}