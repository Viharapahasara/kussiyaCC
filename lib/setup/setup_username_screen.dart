import 'package:flutter/material.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_step_header.dart';
import 'package:kussiya/theme/theme.dart';

class SetupUsernameScreen extends StatefulWidget {
  const SetupUsernameScreen({super.key, required this.controller});

  final ProfileSetupController controller;

  @override
  State<SetupUsernameScreen> createState() => _SetupUsernameScreenState();
}

class _SetupUsernameScreenState extends State<SetupUsernameScreen> {
  late final TextEditingController _usernameCtrl;

  @override
  void initState() {
    super.initState();
    final initial = widget.controller.data.username.isNotEmpty
        ? widget.controller.data.username
        : widget.controller.defaultHandle;
    _usernameCtrl = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final suggestions = widget.controller.usernameSuggestions;

    return Stack(
      fit: StackFit.expand,
      children: [
       /* Image.network(
          'https://images.pexels.com/photos/7234281/pexels-photo-7234281.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),*/
        ColoredBox(color: c.surface.withValues(alpha: 0.5)),
        SafeArea(
          child: Padding(
           padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SetupStepHeader(
                  step: 2,
                  onBack: widget.controller.previousStep,
                  onSkip: widget.controller.nextStep,
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Choose your username', style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'We created this from your name. Feel free to edit it or pick another suggestion below.',
                          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),
                        Text('Username', style: t.labelMedium?.copyWith(color: c.onSurface)),
                        const SizedBox(height: AppSpacing.gutterXs),
                        TextField(
                          controller: _usernameCtrl,
                          decoration:  InputDecoration(prefixText: '@', fillColor: c.surfaceContainerLowest.withValues(alpha: 0.6)),
                          onChanged: (v) => setState(() => widget.controller.data.username = v.trim()),
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        Text('Suggestions based on your name', style: t.labelSmall?.copyWith(color: c.onSurfaceVariant)),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Wrap(
                          spacing: AppSpacing.gutterSm,
                          runSpacing: AppSpacing.gutterSm,
                          children: suggestions.map((handle) {
                            final selected = _usernameCtrl.text.trim() == handle;
                            return ChoiceChip(
                              label: Text('@$handle'),
                              selected: selected,
                              onSelected: (_) => setState(() {
                                _usernameCtrl.text = handle;
                                widget.controller.data.username = handle;
                              }),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
               const Spacer(),
              // const SizedBox(height: AppSpacing.gutterMd),
                FilledButton(
                  onPressed: () {
                    widget.controller.data.username = _usernameCtrl.text.trim();
                    widget.controller.nextStep();
                  },
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}