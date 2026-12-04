import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  bool _googleInitialized = false;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// TODO: Database (Firestore) හැදුවම email එක register වෙලාද කියලා මෙතනින් check කරන්න
  Future<bool?> isEmailRegistered(String email) async {
    return null; // null = දැනට Firebase Auth error code එකෙන් check කරනවා
  }

 Future<bool> isProfileComplete(String uid) async {
  final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
  return doc.data()?['profileCompleted'] == true;
}

  Future<void> signInWithEmail(String email, String password) async {
    final registered = await isEmailRegistered(email);
    if (registered == false) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUpWithEmail(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (name.isNotEmpty) {
      await cred.user?.updateDisplayName(name);
    }
    await _auth.signOut(); // ආයෙත් මුලට (Login) යන්න
  }

  Future<bool> signInWithGoogle() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCred = await _auth.signInWithCredential(credential);

    final isNew = userCred.additionalUserInfo?.isNewUser ?? false;
    if (isNew) {
      await userCred.user?.delete();
      await GoogleSignIn.instance.signOut();
      return true;
    }
    return false;
  }

  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  String friendlyError(Object error) {
    debugPrint('AUTH ERROR: $error'); // Terminal එකේ ඇත්ත error එක පෙන්නයි
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'Please enter a valid email address.',
        'user-not-found' => 'No account found. Please create a new account.',
        'wrong-password' || 'invalid-credential' => 'Incorrect password. Please try again.',
        'email-already-in-use' => 'An account already exists for this email.',
        'weak-password' => 'Use a stronger password (at least 6 characters).',
        _ => error.message ?? 'Authentication failed. Try again.',
      };
    }
    return error.toString(); // දැනට error එක කෙලින්ම පෙන්නන්න
  }

  /// TODO: ඇත්ත Email OTP service එකක් (Cloud Function / EmailJS) මෙතනට connect කරන්න
  Future<void> sendEmailOtp(String email) async {
    debugPrint('OTP sent to $email (Test code: 123456)');
  }

  Future<bool> verifyEmailOtp(String email, String code) async {
    return code == '123456'; // Test code
  }

  
}