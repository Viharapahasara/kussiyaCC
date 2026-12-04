import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kussiya/theme/theme.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.onVerify,
    this.onResend,
    this.onBack,
  });

  final String email;
  final Future<void> Function(String code)? onVerify;
  final Future<void> Function()? onResend;
  final VoidCallback? onBack;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  Future<void> _submit() async {
    if (_code.length < 6 || _isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onVerify?.call(_code);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _isLoading ? null : widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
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
                  CircleAvatar(
                    radius: AppSpacing.gutterLg,
                    backgroundColor: c.secondaryContainer,
                    foregroundColor: c.primary,
                    child: const Icon(Icons.mark_email_read_outlined),
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  Text(
                    'Verify your email',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.gutterXs),
                  Text.rich(
                    TextSpan(
                      text: 'Enter the 6-digit code sent to ',
                      style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                      children: [
                        TextSpan(
                          text: widget.email,
                          style: t.labelLarge?.copyWith(color: c.onSurface),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.gutterXl),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.gutterMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: List.generate(6, (i) {
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(right: i < 5 ? AppSpacing.gutterSm : 0),
                                  child: TextField(
                                    controller: _controllers[i],
                                    focusNode: _focusNodes[i],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    maxLength: 1,
                                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                    style: AppTextStyles.titleLg.copyWith(
                                      color: c.onSurface,
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                    decoration: const InputDecoration(
                                      counterText: '',
                                      hintText: '·',
                                      contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.gutterSm),
                                    ),
                                    onChanged: (val) {
                                      if (val.isNotEmpty && i < 5) {
                                        _focusNodes[i + 1].requestFocus();
                                      } else if (val.isEmpty && i > 0) {
                                        _focusNodes[i - 1].requestFocus();
                                      }
                                    },
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          FilledButton(
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? SizedBox.square(
                                    dimension: AppSpacing.gutterMd,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: c.onPrimary),
                                  )
                                : const Text('Verify email'),
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Didn't get the code?", style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                              TextButton(
                                onPressed: _isLoading ? null : () => widget.onResend?.call(),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text('Resend code', style: t.labelMedium?.copyWith(color: c.primary)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}