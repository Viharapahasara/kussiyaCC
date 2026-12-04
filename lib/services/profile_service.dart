import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kussiya/data/profile_data.dart';

class ProfileService extends ChangeNotifier {
  ProfileService._();
  static final instance = ProfileService._();

  final _users = FirebaseFirestore.instance.collection('users');

  ProfileData? _profile;
  ProfileData? get profile => _profile;

  /// Log වුණාම account එක DB එකේ තියෙනවද බලලා, නැත්නම් හදලා, profile load කරනවා
  Future<bool> loadOrCreateUser(User user) async {
    final ref = _users.doc(user.uid);
    final doc = await ref.get();

    if (!doc.exists) {
      await ref.set({
        'uid': user.uid,
        'email': user.email,
        'profileCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _profile = null;
      notifyListeners();
      return false;
    }

    final map = doc.data()!;
    if (map['profileCompleted'] == true) {
      _profile = ProfileData.fromMap(map);
      notifyListeners();
      return true;
    }

    _profile = null;
    notifyListeners();
    return false;
  }

  /// Setup / Edit වලදී Firestore + Provider දෙකටම save කරනවා
  Future<void> saveProfile(ProfileData data, {bool skipped = false}) async {
    final id = FirebaseAuth.instance.currentUser?.uid;
    if (id == null) return;

    await _users.doc(id).set(
      skipped ? {'profileCompleted': true} : data.toMap(),
      SetOptions(merge: true),
    );
    _profile = data.copyWith(profileCompleted: true);
    notifyListeners();
  }

  /// Sign out වෙද්දී clear කරනවා
  void clear() {
    _profile = null;
    notifyListeners();
  }
}