import 'package:flutter/material.dart';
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

  final void Function(String email, String password)? onSignIn;
  final VoidCallback? onGoogleSignIn;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onGoToSignUp;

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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://i.pinimg.com/736x/c6/bf/04/c6bf048be72438e01605b0ef87ba807d.jpg',
            fit: BoxFit.cover,
          ),
          /* ColoredBox(
        color: c.surface.withValues(alpha: 0.75),
      ),*/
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
                        child: const Icon(Icons.soup_kitchen),
                      ),*/
                      const SizedBox(height: AppSpacing.gutterMd),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Welcome to',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.headlineLgMobile.copyWith(
                              color: c.onSurface,
                            ),
                          ),
                          Logo(),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      const SizedBox(height: AppSpacing.gutterXl),

                      Card(
                        color: c.background.withValues(alpha: 0.6),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.gutterMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              /* Text(
                                'Plan meals, track your kitchen, and cook with ease',
                                textAlign: TextAlign.center,
                                style: t.bodyMedium?.copyWith(
                                  color: c.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterXl),*/
                              Text(
                                'Email address',
                                style: t.labelMedium?.copyWith(
                                  color: c.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'kavindu@example.com',
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Password',
                                    style: t.labelMedium?.copyWith(
                                      color: c.onSurface,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: widget.onForgotPassword,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterXs,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      'Forgot?',
                                      style: t.labelSmall?.copyWith(
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              TextField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  hintText: 'Enter your password',
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: c.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterMd),
                              FilledButton(
                                
                                onPressed: () => widget.onSignIn?.call(
                                  _emailController.text.trim(),
                                  _passwordController.text,
                                ),
                                child: const Text('Sign in'),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.gutterMd,
                                ),
                                child: Row(
                                  children: [
                                    const Expanded(child: Divider()),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterSm,
                                      ),
                                      child: Text(
                                        'or',
                                        style: t.bodySmall?.copyWith(
                                          color: c.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider()),
                                  ],
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: widget.onGoogleSignIn,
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
                          Text(
                            'New to Kussiya?',
                            style: t.bodyMedium?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onGoToSignUp,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutterXs,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Create account',
                              style: t.labelLarge?.copyWith(color: c.primary),
                            ),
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
