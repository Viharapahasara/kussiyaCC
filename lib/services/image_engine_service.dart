import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kussiya/secrets.dart';

class ImageEngineService {
  ImageEngineService._();
  static final instance = ImageEngineService._();

  static const _pixabayKey = AppSecrets.pixabayKey;
  static const _geminiKey = AppSecrets.geminiKey;

  final _keywordsCol = FirebaseFirestore.instance.collection('food_keywords');

  /// Firestore document ID වලට safe key එකක් හදනවා (Sinhala/Tamil/English)
  String _docId(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'[/\\.\s]+'), '_');

  /// 1. Local Cache -> 2. Firestore Shared Dictionary -> 3. Gemini AI + Pixabay
  Future<String?> findImageUrl(String rawTitle) async {
    final clean = rawTitle.trim().toLowerCase();
    if (clean.isEmpty) return null;

    final docId = _docId(clean);
    final localKey = 'img_cache_$docId';

    // Step 1: Phone එකේ local cache check කරනවා
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(localKey);
      if (cached != null) return cached;
    } catch (_) {}

    // Step 2: Firestore shared `food_keywords` dictionary එකේ බලනවා (0 AI calls!)
    try {
      final doc = await _keywordsCol.doc(docId).get();
      final savedUrl = doc.data()?['imageUrl'] as String?;
      if (savedUrl != null && savedUrl.isNotEmpty) {
        await prefs?.setString(localKey, savedUrl);
        return savedUrl;
      }
    } catch (e) {
      debugPrint('Firestore cache read error: $e');
    }

    // Step 3: Cache එකේ නැත්නම් Gemini AI වලින් English culinary food term එක ගන්නවා
    final foodQuery = await _toEnglishFoodTerm(clean);

    // Step 4: Pixabay එකෙන් food photo එක search කරනවා
    final imageUrl = await _searchPixabayFood(foodQuery);
    if (imageUrl == null) return null;

    // Step 5: අනිත් users ලටත් AI call නොකර ගන්න Firestore + Local save කරනවා
    await prefs?.setString(localKey, imageUrl);
    try {
      await _keywordsCol.doc(docId).set({
        'raw': clean,
        'englishQuery': foodQuery,
        'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore cache write error: $e');
    }

    return imageUrl;
  }

  /// English / Singlish / සිංහල / தமிழ் ඕනෑම වචනයක් clean food search term එකක් කරනවා
  Future<String> _toEnglishFoodTerm(String input) async {
    if (_geminiKey.startsWith('ඔයාගේ')) {
      debugPrint('GEMINI KEY MISSING!');
      return input;
    }

    try {
     final uri = Uri.https(
        'generativelanguage.googleapis.com',
        '/v1beta/models/gemini-3.5-flash-lite:generateContent',
        {'key': _geminiKey.trim()},
      );
      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Translate/identify "$input" (English, Singlish, Sinhala, or Tamil) '
                    'into the exact 1-3 word English name of the food or cooking ingredient '
                    '(e.g. "පරිප්පු" -> "red lentils", "කැරට්" -> "carrot", '
                    '"parippu" -> "red lentils", "பருப்பு" -> "lentils", '
                    '"chicken" -> "cooked chicken"). '
                    'Reply ONLY with the English word(s), nothing else.'
              }
            ]
          }
        ]
      });

      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      if (res.statusCode != 200) {
        debugPrint('GEMINI ERROR ${res.statusCode}: ${res.body}');
        return input;
      }

      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final text = json['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
      final cleaned = text?.trim().replaceAll(RegExp(r'["\n]'), '');
      debugPrint('GEMINI [$input] -> $cleaned');
      return (cleaned != null && cleaned.isNotEmpty) ? cleaned : input;
    } catch (e) {
      debugPrint('Gemini exception: $e');
      return input;
    }
  }

  /// Pixabay එකෙන් food category photo එකක් ගන්නවා
  Future<String?> _searchPixabayFood(String query) async {
    try {
      final uri = Uri.https('pixabay.com', '/api/', {
        'key': _pixabayKey.trim(),
        'q': query,
        'image_type': 'photo',
        'category': 'food',
        'safesearch': 'true',
        'per_page': '3',
      });
      final res = await http.get(uri);
      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final hits = data['hits'] as List?;
      if (hits == null || hits.isEmpty) return null;

      return hits.first['webformatURL'] as String?;
    } catch (e) {
      debugPrint('Pixabay error: $e');
      return null;
    }
  }

  /// Phone එකේ local image cache ඔක්කොම clear කරනවා
  Future<void> clearLocalCache() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      if (key.startsWith('img_cache_')) {
        await prefs.remove(key);
      }
    }
  }
}