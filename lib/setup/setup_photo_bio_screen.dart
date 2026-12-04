import 'package:flutter/material.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_step_header.dart';
import 'package:kussiya/theme/theme.dart';

class SetupPhotoBioScreen extends StatefulWidget {
  const SetupPhotoBioScreen({super.key, required this.controller});

  final ProfileSetupController controller;

  @override
  State<SetupPhotoBioScreen> createState() => _SetupPhotoBioScreenState();
}

class _SetupPhotoBioScreenState extends State<SetupPhotoBioScreen> {
  late final TextEditingController _bioCtrl;

  @override
  void initState() {
    super.initState();
    _bioCtrl = TextEditingController(text: widget.controller.data.bio);
  }

  @override
  void dispose() {
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final photoUrl = widget.controller.data.photoUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupStepHeader(
          step: 3,
          onBack: widget.controller.previousStep,
          onSkip: widget.controller.nextStep,
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        Text('Add a photo & bio', style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          'Upload a profile photo and write a short About me so fellow home cooks know you.',
          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.gutterMd),
            child: Column(
              children: [
                CircleAvatar(
                  radius: AppSpacing.gutterXl,
                  backgroundColor: c.surfaceContainerLow,
                  backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                  child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                ActionChip(
                  avatar: const Icon(Icons.upload),
                  label: const Text('Upload photo'),
                  onPressed: () {
                    // TODO: image_picker add කරලා gallery එකෙන් photo select කරන්න
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Photo upload coming soon.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('About me', style: t.labelMedium?.copyWith(color: c.onSurface)),
            Text('${_bioCtrl.text.length}/160', style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        TextField(
          controller: _bioCtrl,
          maxLines: 3,
          maxLength: 160,
          decoration: const InputDecoration(
            hintText: 'Tell others what you love to cook...',
            counterText: '',
          ),
          onChanged: (v) => setState(() => widget.controller.data.bio = v),
        ),
        const Spacer(),
        FilledButton(
          onPressed: () {
            widget.controller.data.bio = _bioCtrl.text.trim();
            widget.controller.nextStep();
          },
          child: const Text('Continue'),
        ),
      ],
    );
  }
}