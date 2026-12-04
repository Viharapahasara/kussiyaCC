import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kussiya/theme/logo.dart';
import 'package:kussiya/theme/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onSignIn,
    this.onGoogleSignIn,
    this.onForgotPassword,
    this.onGoToSignUp,
  });

  final Future<void> Function(String email, String password)? onSignIn;
  final Future<void> Function()? onGoogleSignIn;
  final Future<void> Function(String email)? onForgotPassword;
  final VoidCallback? onGoToSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onSignIn?.call(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onGoogleSignIn?.call();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
         Image.network(
          'https://images.pexels.com/photos/35679358/pexels-photo-35679358.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),
        ColoredBox(color: c.surface.withValues(alpha: 0.5)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                  vertical: AppSpacing.gutterXl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                       /* CircleAvatar(
                          radius: AppSpacing.gutterLg,
                          backgroundColor: c.secondaryContainer,
                          foregroundColor: c.primary,
                          child: const Icon(Icons.eco),
                        ),*/
                        const SizedBox(height: AppSpacing.gutterMd),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Welcome to ',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.headlineLg.copyWith(color: c.onSurface),
                            ),
                            Logo()
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Plan meals, track your kitchen, and cook with ease',
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                        ),
                         const SizedBox(height: AppSpacing.gutterXs*12),
                        const SizedBox(height: AppSpacing.gutterXl),
                        Card(
                        /*  shape: RoundedRectangleBorder(
                            side: BorderSide.none,
                          ),*/
                          color: c.background.withValues(alpha: 0.5),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.gutterMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('Email address', style: t.labelMedium?.copyWith(color: c.onSurface)),
                                const SizedBox(height: AppSpacing.gutterXs),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(hintText: 'kavindu@example.com'),
                                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Password', style: t.labelMedium?.copyWith(color: c.onSurface)),
                                    TextButton(
                                      onPressed: _isLoading
                                          ? null
                                          : () => widget.onForgotPassword?.call(_emailController.text.trim()),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterXs),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text('Forgot?', style: t.labelSmall?.copyWith(color: c.primary)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    hintText: 'Enter your password',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                FilledButton(
                                  onPressed: _isLoading ? null : _submit,
                                  child: _isLoading
                                      ? SizedBox.square(
                                          dimension: AppSpacing.gutterMd,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: c.onPrimary),
                                        )
                                      : const Text('Sign in'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterMd),
                                  child: Row(
                                    children: [
                                      const Expanded(child: Divider()),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm),
                                        child: Text('or', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                                      ),
                                      const Expanded(child: Divider()),
                                    ],
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed: _isLoading ? null : _googleSignIn,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.surfaceContainerLow.withValues(alpha: 0.6),
                                    foregroundColor: c.onSurface,
                                  ),
                                  icon: const FaIcon(FontAwesomeIcons.google, size: AppSpacing.gutterMd),
                                  label: const Text('Continue with Google'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('New to Kussiya?', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                            TextButton(
                              onPressed: _isLoading ? null : widget.onGoToSignUp,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterXs),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text('Create account', style: t.labelLarge?.copyWith(color: c.primary)),
                            ),
                          ],
                        ),
                         const SizedBox(height: AppSpacing.gutterMd*5),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}