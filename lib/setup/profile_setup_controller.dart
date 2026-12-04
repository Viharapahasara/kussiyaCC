import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kussiya/data/profile_data.dart';


/// Firestore `users/{uid}` collection එකට save කරන්න ready profile data model එක


class ProfileSetupController extends ChangeNotifier {
  ProfileSetupController() {
    _prefillFromFirebaseUser();
  }

  final ProfileData data = ProfileData();
  int currentStep =
      0; // 0 = Welcome, 1 = Name, 2 = Username, 3 = Photo/Bio, 4 = Finish
  bool isSaving = false;

  /// Google / Email login එකෙන් එන name සහ photo auto-fill කරනවා
  void _prefillFromFirebaseUser() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final displayName = (user.displayName ?? '').trim();
    if (displayName.isNotEmpty) {
      final parts = displayName.split(RegExp(r'\s+'));
      data.firstName = parts.first;
      if (parts.length > 1) {
        data.lastName = parts.sublist(1).join(' ');
      }
    }
    data.photoUrl = user.photoURL;
    data.username = defaultHandle;
  }

  /// නම අනුව default @username suggestion එක හදනවා
  String get defaultHandle {
    final first = data.firstName.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    return '${first.isEmpty ? 'chef' : first}.cook';
  }

  List<String> get usernameSuggestions {
    final first = data.firstName.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final last = data.lastName.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    final f = first.isEmpty ? 'chef' : first;
    return [
      '$f.cook',
      if (last.isNotEmpty) '$f.$last',
      if (last.isNotEmpty) '${f[0]}.$last',
    ];
  }

  void goToStep(int step) {
    currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    if (currentStep == 1 && data.username.isEmpty) {
      data.username = defaultHandle;
    }
    if (currentStep < 4) {
      currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      currentStep--;
      notifyListeners();
    }
  }

  /// Profile data Firestore එකට save කරන තැන
  Future<void> saveProfile({bool skipped = false}) async {
    isSaving = true;
    notifyListeners();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      debugPrint(
        'Profile ready for uid=$uid: ${skipped ? {'profileCompleted': true} : data.toMap()}',
      );
      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .set(
              skipped ? {'profileCompleted': true} : data.toMap(),
              SetOptions(merge: true),
            );
      }
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
