import 'package:flutter/material.dart';
import 'package:kussiya/setup/profile_setup_controller.dart';
import 'package:kussiya/setup/setup_step_header.dart';
import 'package:kussiya/theme/theme.dart';

class SetupFinishScreen extends StatelessWidget {
  const SetupFinishScreen({
    super.key,
    required this.controller,
    required this.onFinish,
  });

  final ProfileSetupController controller;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final d = controller.data;
    final displayName = d.fullName.isNotEmpty ? d.fullName : 'Chef';

    return Stack(
      fit: StackFit.expand,
      children: [
         Image.network(
          'https://images.pexels.com/photos/6127320/pexels-photo-6127320.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),
        ColoredBox(color: c.surface.withValues(alpha: 0.5)),
        SafeArea(
          child: Padding(
           padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SetupStepHeader(step: 4, onBack: controller.previousStep),
                const Spacer(),
                Center(
                  child: CircleAvatar(
                    radius: AppSpacing.gutterLg,
                    backgroundColor: c.primary,
                    foregroundColor: c.onPrimary,
                    child: const Icon(Icons.check),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Text(
                  "You're all set, ${d.firstName.isNotEmpty ? d.firstName : 'Chef'}!",
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Your Kussiya profile is ready. You can edit any of these details later in Account.',
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Card(
                  color: c.background.withValues(alpha: 0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: AppSpacing.gutterLg,
                              backgroundColor: c.surfaceContainerLow,
                              backgroundImage: d.photoUrl != null ? NetworkImage(d.photoUrl!) : null,
                              child: d.photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                            ),
                            const SizedBox(width: AppSpacing.gutterMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(displayName, style: t.titleLarge?.copyWith(color: c.onSurface)),
                                  Text(
                                    '@${d.username.isNotEmpty ? d.username : controller.defaultHandle}'
                                    '${d.age != null ? ' · Age ${d.age}' : ''}',
                                    style: t.labelMedium?.copyWith(color: c.primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (d.bio.isNotEmpty) ...[
                          const Divider(height: AppSpacing.gutterLg),
                          Text('About me', style: t.labelSmall?.copyWith(color: c.onSurfaceVariant)),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(d.bio, style: t.bodySmall?.copyWith(color: c.onSurface)),
                        ],
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: controller.isSaving ? null : onFinish,
                  child: const Text('Finish'),
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                FilledButton(
                  onPressed: () => controller.goToStep(1),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondaryContainer,
                    foregroundColor: c.onSecondaryContainer,
                  ),
                  child: const Text('Edit details'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}