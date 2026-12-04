import 'package:flutter/material.dart';
import 'package:kussiya/theme/logo.dart';
import 'package:kussiya/theme/theme.dart';

class SetupWelcomeScreen extends StatelessWidget {
  const SetupWelcomeScreen({
    super.key,
    required this.onStart,
    required this.onSkip,
  });

  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          'https://images.pexels.com/photos/40156160/pexels-photo-40156160.jpeg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),
        ColoredBox(color: c.surface.withValues(alpha: 0.7)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                      /*  CircleAvatar(
                          backgroundColor: c.primary,
                          foregroundColor: c.onPrimary,
                          child: const Icon(Icons.restaurant_menu),
                        ),*/
                        const SizedBox(width: AppSpacing.gutterSm),
                        /*Text('Kussiya', style: t.headlineMedium?.copyWith(color: c.onSurface)),*/
                        Logo(),
                      ],
                    ),
                    TextButton(
                      onPressed: onSkip,
                      child: Text('Skip for now', style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
                    ),
                  ],
                ),
                const Spacer(),
               /* Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterMd),
                    child: Icon(Icons.person_add_outlined, color: c.primary, size: AppSpacing.gutterLg),
                  ),
                ),*/
                const SizedBox(height: AppSpacing.gutterMd),
                Text(
                  'Set up your profile?',
                  style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Take a quick moment to personalize your Kussiya kitchen profile, or skip and finish it anytime from Account.',
                  style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.gutterLg),
                Card(
                  shape: RoundedRectangleBorder(
                            side: BorderSide.none,
                          ),
                  color: c.background.withValues(alpha: 0),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.gutterMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('What you can add', style: t.titleMedium?.copyWith(color: c.onSurface)),
                        const SizedBox(height: AppSpacing.gutterMd),
                        _StepInfoRow(icon: Icons.badge_outlined, title: 'Name & @username', subtitle: "We'll suggest a handle you can customize"),
                        const Divider(height: AppSpacing.gutterLg),
                        _StepInfoRow(icon: Icons.photo_camera_outlined, title: 'Profile photo', subtitle: 'Upload a picture for your community recipes'),
                        const Divider(height: AppSpacing.gutterLg),
                        _StepInfoRow(icon: Icons.edit_note_outlined, title: 'About me', subtitle: 'Share a short cooking bio (optional)'),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton(onPressed: onStart, child: const Text('Yes, set up profile')),
                const SizedBox(height: AppSpacing.gutterSm),
                FilledButton(
                  onPressed: onSkip,
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondaryContainer,
                    foregroundColor: c.onSecondaryContainer,
                  ),
                  child: const Text('Skip for now'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepInfoRow extends StatelessWidget {
  const _StepInfoRow({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: c.surfaceContainerLow,
          foregroundColor: c.primary,
          child: Icon(icon),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.titleMedium?.copyWith(color: c.onSurface)),
              Text(subtitle, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}