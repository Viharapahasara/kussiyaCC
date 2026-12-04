import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_step_header.dart';
import 'package:kussiya/theme/theme.dart';

class SetupNameScreen extends StatefulWidget {
  const SetupNameScreen({super.key, required this.controller});

  final ProfileSetupController controller;

  @override
  State<SetupNameScreen> createState() => _SetupNameScreenState();
}

class _SetupNameScreenState extends State<SetupNameScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstCtrl;
  late final TextEditingController _lastCtrl;
  late final TextEditingController _ageCtrl;

  @override
  void initState() {
    super.initState();
    final d = widget.controller.data;
    _firstCtrl = TextEditingController(text: d.firstName);
    _lastCtrl = TextEditingController(text: d.lastName);
    _ageCtrl = TextEditingController(text: d.age?.toString() ?? '');
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    if (!_formKey.currentState!.validate()) return;
    widget.controller.data
      ..firstName = _firstCtrl.text.trim()
      ..lastName = _lastCtrl.text.trim()
      ..age = int.tryParse(_ageCtrl.text.trim());
    widget.controller.nextStep();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.pexels.com/photos/37179402/pexels-photo-37179402.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),
        ColoredBox(color: c.surface.withValues(alpha: 0.4)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SetupStepHeader(
                    step: 1,
                    onBack: widget.controller.previousStep,
                    onSkip: widget.controller.nextStep,
                  ),
                  const SizedBox(height: AppSpacing.gutterLg),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "What's your name?",
                            style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            "We'll use your details to personalize your profile and suggest a username.",
                            style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),
                          Text(
                            'First name',
                            style: t.labelMedium?.copyWith(color: c.onSurface),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          TextFormField(
                            controller: _firstCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: 'e.g. Kussiya',
                              fillColor: c.surfaceContainerLowest.withValues(alpha: 0.6),
                            ),
                            onChanged: (v) => setState(() => widget.controller.data.firstName = v),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter your first name'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          Text(
                            'Last name',
                            style: t.labelMedium?.copyWith(color: c.onSurface),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          TextFormField(
                            controller: _lastCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: 'e.g. Chef',
                              fillColor: c.surfaceContainerLowest.withValues(alpha: 0.6),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          Text(
                            'Age',
                            style: t.labelMedium?.copyWith(color: c.onSurface),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          TextFormField(
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: InputDecoration(
                              hintText: 'e.g. 24',
                              fillColor: c.surfaceContainerLowest.withValues(alpha: 0.6),
                            ),
                            validator: (v) {
                              final age = int.tryParse(v ?? '');
                              if (age == null || age < 10 || age > 110) {
                                return 'Enter a valid age';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.gutterMd),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.gutterMd),
                            decoration: BoxDecoration(
                              color: c.surfaceContainerLow.withValues(alpha: 0.6),
                              borderRadius: AppRadius.borderMd,
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.alternate_email, color: c.primary),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Expanded(
                                  child: Text(
                                    'Next up: @${widget.controller.defaultHandle}',
                                    style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  FilledButton(
                    onPressed: _saveAndContinue,
                    child: const Text('Continue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}