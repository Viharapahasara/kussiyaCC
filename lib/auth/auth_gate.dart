import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/auth/signIn.dart';
import 'package:kussiya/auth/signUp.dart';
import 'package:kussiya/auth/verification.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/navigation/main_shell.dart';
import 'package:kussiya/pages/home_screen.dart';
import 'package:kussiya/services/auth_service.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/setup/setup_flow.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showSignUp = false;
  bool _needsEmailOtp = false;
  bool _setupDone = false;

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _handleEmailSignIn(String email, String password) async {
    setState(() => _needsEmailOtp = true);
    try {
      await AuthService.instance.signInWithEmail(email, password);
      await AuthService.instance.sendEmailOtp(email);
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _needsEmailOtp = false);
      if (e.code == 'user-not-found') {
        _showMessage('Email not registered. Please create an account.');
        setState(() => _showSignUp = true);
      } else {
        _showMessage(AuthService.instance.friendlyError(e));
      }
    } catch (e) {
      if (mounted) setState(() => _needsEmailOtp = false);
      _showMessage(AuthService.instance.friendlyError(e));
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      await AuthService.instance.signInWithGoogle();
    } catch (e) {
      _showMessage(AuthService.instance.friendlyError(e));
    }
  }

  Future<void> _handleSignUp(String name, String email, String password) async {
    try {
      await AuthService.instance.signUpWithEmail(name, email, password);
      _showMessage('Account created! Please sign in.');
      setState(() => _showSignUp = false);
    } catch (e) {
      _showMessage(AuthService.instance.friendlyError(e));
    }
  }

  Future<void> _handleSignOut() async {
    await AuthService.instance.signOut();
    PantryService.instance.stopListening();
    ProfileService.instance.clear();
    if (mounted) {
      setState(() => _setupDone = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      initialData: FirebaseAuth.instance.currentUser,
      stream: AuthService.instance.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final user = snapshot.data;

        if (user != null && _needsEmailOtp) {
          return VerifyEmailScreen(
            email: user.email ?? '',
            onVerify: (code) async {
              final ok = await AuthService.instance.verifyEmailOtp(user.email ?? '', code);
              if (ok) {
                if (mounted) setState(() => _needsEmailOtp = false);
              } else {
                _showMessage('Invalid code. Try 123456 for testing.');
              }
            },
            onResend: () async {
              await AuthService.instance.sendEmailOtp(user.email ?? '');
              _showMessage('Verification code resent.');
            },
            onBack: () async {
              await _handleSignOut();
              if (mounted) setState(() => _needsEmailOtp = false);
            },
          );
        }

        if (user != null) {
          if (_setupDone) {
            return MainShell(onSignOut: _handleSignOut);
          }

          return FutureBuilder<bool>(
            future: ProfileService.instance.loadOrCreateUser(user),
            builder: (context, profileSnap) {
              if (profileSnap.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              if (profileSnap.hasError) {
                debugPrint('Profile check error: ${profileSnap.error}');
              }
              if (profileSnap.data == true) {
                return MainShell(onSignOut: _handleSignOut);
              }
              return SetupFlow(
                onCompleted: (ProfileData data) {
                  setState(() => _setupDone = true);
                },
              );
            },
          );
        }

        if (_showSignUp) {
          return SignUpScreen(
            onSignUp: _handleSignUp,
            onGoogleSignUp: _handleGoogleSignIn,
            onGoToSignIn: () => setState(() => _showSignUp = false),
          );
        }

        return LoginScreen(
          onSignIn: _handleEmailSignIn,
          onGoogleSignIn: _handleGoogleSignIn,
          onForgotPassword: (email) async {
            if (!email.contains('@')) {
              _showMessage('Enter your email address first.');
              return;
            }
            try {
              await AuthService.instance.sendPasswordReset(email);
              _showMessage('Password reset email sent.');
            } catch (e) {
              _showMessage(AuthService.instance.friendlyError(e));
            }
          },
          onGoToSignUp: () => setState(() => _showSignUp = true),
        );
      },
    );
  }
}