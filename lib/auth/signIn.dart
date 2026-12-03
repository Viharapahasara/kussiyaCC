import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const KussiyaApp());

/// Design tokens (from the Tailwind config, light theme)
class AppColors {
  static const surface = Color(0xFFFAFAFA);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF4F4F4);
  static const surfaceContainer = Color(0xFFEEEEEE);
  static const onSurface = Color(0xFF121212);
  static const onSurfaceVariant = Color(0xFF6A6A6A);
  static const primary = Color(0xFF141414);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF2E2E2E);
  static const secondaryContainer = Color(0xFFEBEBEB);
  static const outlineVariant = Color(0xFFE5E5E5);
}

class KussiyaApp extends StatelessWidget {
  const KussiyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kussiya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.surface,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
        ),
        textTheme: GoogleFonts.instrumentSansTextTheme(),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    // TODO: add your sign-in logic here
    debugPrint('Sign in: ${_emailController.text}');
  }

  void _signInWithGoogle() {
    // TODO: add Google sign-in here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _BrandHeader(),
                  const SizedBox(height: 32),
                  _buildSignInCard(),
                  const SizedBox(height: 32),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email
          const _FieldLabel('Email address'),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            style: _bodyStyle(14, AppColors.onSurface),
            decoration: _inputDecoration('kavindu@example.com'),
          ),
          const SizedBox(height: 16),

          // Password
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _FieldLabel('Password'),
              GestureDetector(
                onTap: () {
                  // TODO: navigate to forgot password
                },
                child: Text(
                  'Forgot?',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 11,
                    height: 14 / 11,
                    letterSpacing: 0.25,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _signIn(),
            style: _bodyStyle(14, AppColors.onSurface),
            decoration: _inputDecoration('Enter your password').copyWith(
              contentPadding:
                  const EdgeInsets.only(left: 14, right: 40, top: 12, bottom: 12),
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 40, minHeight: 40),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                padding: EdgeInsets.zero,
                iconSize: 19,
                color: AppColors.onSurfaceVariant,
                hoverColor: Colors.transparent,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Sign in button
          FilledButton(
            onPressed: _signIn,
            style: ButtonStyle(
              elevation: const WidgetStatePropertyAll(0),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              foregroundColor:
                  const WidgetStatePropertyAll(AppColors.onPrimary),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return AppColors.primaryContainer;
                }
                return AppColors.primary;
              }),
            ),
            child: Text('Sign in', style: _labelLg(AppColors.onPrimary)),
          ),
          const SizedBox(height: 16),

          // Divider
          Row(
            children: [
              const Expanded(child: _Line()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'or',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 12,
                    height: 16 / 12,
                    letterSpacing: 0.1,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const Expanded(child: _Line()),
            ],
          ),
          const SizedBox(height: 16),

          // Google button
          FilledButton.icon(
            onPressed: _signInWithGoogle,
            icon: const Icon(Icons.person_outline, size: 18),
            label: Text('Continue with Google',
                style: _labelLg(AppColors.onSurface)),
            style: ButtonStyle(
              elevation: const WidgetStatePropertyAll(0),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              foregroundColor:
                  const WidgetStatePropertyAll(AppColors.onSurface),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.pressed)) {
                  return AppColors.surfaceContainer;
                }
                return AppColors.surfaceContainerLow;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        text: 'New to Kussiya? ',
        style: _bodyStyle(14, AppColors.onSurfaceVariant),
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () {
                // TODO: navigate to sign up
              },
              child: Text('Create account', style: _labelLg(AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- helpers ----------

  InputDecoration _inputDecoration(String hint) {
    final radius = BorderRadius.circular(16);
    return InputDecoration(
      hintText: hint,
      hintStyle: _bodyStyle(14, AppColors.onSurfaceVariant),
      filled: true,
      fillColor: AppColors.surfaceContainerLow,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      enabledBorder:
          OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: AppColors.primary, width: 1),
      ),
    );
  }

  TextStyle _bodyStyle(double size, Color color) => GoogleFonts.instrumentSans(
        fontSize: size,
        height: 20 / 14,
        color: color,
      );

  TextStyle _labelLg(Color color) => GoogleFonts.instrumentSans(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: color,
      );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            color: AppColors.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.eco, size: 24, color: AppColors.primary),
        ),
        const SizedBox(height: 12),
        Text(
          'Welcome to Kussiya',
          textAlign: TextAlign.center,
          style: GoogleFonts.alata(
            fontSize: 24,
            height: 30 / 24,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Plan meals, track your kitchen, and cook with ease',
          textAlign: TextAlign.center,
          style: GoogleFonts.instrumentSans(
            fontSize: 14,
            height: 20 / 14,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.instrumentSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    // outline-variant at 50% opacity
    return Container(height: 1, color: const Color(0x80E5E5E5));
  }
}