import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    super.key,
    this.onSignUp,
    this.onGoogleSignUp,
    this.onGoToSignIn,
  });

  final void Function(String name, String email, String password)? onSignUp;
  final VoidCallback? onGoogleSignUp;
  final VoidCallback? onGoToSignIn;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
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
        'https://i.pinimg.com/736x/3a/5d/19/3a5d19013cde356dfd752ee395bc96af.jpg',
        fit: BoxFit.cover,
      ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutterLg,
                  vertical: AppSpacing.gutterXl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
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
                        color: c.background.withValues(alpha: 0.6),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.gutterMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Full name', style: t.labelMedium?.copyWith(color: c.onSurface)),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(hintText: 'Kavindu Perera'),
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              Text('Email address', style: t.labelMedium?.copyWith(color: c.onSurface)),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(hintText: 'kavindu@example.com'),
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              Text('Password', style: t.labelMedium?.copyWith(color: c.onSurface)),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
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
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              Text('Confirm password', style: t.labelMedium?.copyWith(color: c.onSurface)),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
                                controller: _confirmController,
                                obscureText: _obscureConfirm,
                                textInputAction: TextInputAction.done,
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
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              FilledButton(
                                onPressed: () {
                                  if (_passwordController.text == _confirmController.text) {
                                    widget.onSignUp?.call(
                                      _nameController.text.trim(),
                                      _emailController.text.trim(),
                                      _passwordController.text,
                                    );
                                  }
                                },
                                child: const Text('Create account'),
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
                                onPressed: widget.onGoogleSignUp,
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.surfaceContainerLow,
                                  foregroundColor: c.onSurface,
                                ),
                                icon: const Icon(Icons.person_outline),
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
                            onPressed: widget.onGoToSignIn,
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
        ],
      ),
    );
  }
}