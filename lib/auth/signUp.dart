import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kussiya/theme/theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.onSignUp,
    this.onGoogleSignUp,
    this.onGoToSignIn,
  });

  final Future<void> Function(String name, String email, String password)? onSignUp;
  final Future<void> Function()? onGoogleSignUp;
  final VoidCallback? onGoToSignIn;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onSignUp?.call(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignUp() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onGoogleSignUp?.call();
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
            'https://images.pexels.com/photos/8726596/pexels-photo-8726596.jpeg?auto=compress&cs=tinysrgb&w=720',
            fit: BoxFit.cover,),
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
                        Text(
                          'Create your account',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Start organizing your kitchen and discovering recipes',
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.gutterXl),
                        Card(
                         /* shape: RoundedRectangleBorder(
                            //side: BorderSide.none,
                          ),*/
                          color: c.background.withValues(alpha: 0.5),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.gutterMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('Full name', style: t.labelMedium?.copyWith(color: c.onSurface)),
                                const SizedBox(height: AppSpacing.gutterXs),
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(hintText: 'Kavindu Perera'),
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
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
                                Text('Password', style: t.labelMedium?.copyWith(color: c.onSurface)),
                                const SizedBox(height: AppSpacing.gutterXs),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    hintText: 'Create a password',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Text('Confirm password', style: t.labelMedium?.copyWith(color: c.onSurface)),
                                const SizedBox(height: AppSpacing.gutterXs),
                                TextFormField(
                                  controller: _confirmController,
                                  obscureText: _obscureConfirm,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: InputDecoration(
                                    hintText: 'Re-enter your password',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                      icon: Icon(
                                        _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                        color: c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                FilledButton(
                                  onPressed: _isLoading ? null : _submit,
                                  child: _isLoading
                                      ? SizedBox.square(
                                          dimension: AppSpacing.gutterMd,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: c.onPrimary),
                                        )
                                      : const Text('Create account'),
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
                                  onPressed: _isLoading ? null : _googleSignUp,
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
                            Text('Already have an account?', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                            TextButton(
                              onPressed: _isLoading ? null : widget.onGoToSignIn,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterXs),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text('Sign in', style: t.labelLarge?.copyWith(color: c.primary)),
                            ),
                          ],
                        ),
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