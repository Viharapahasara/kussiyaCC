import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

/// Steps 1–4 වල උඩින් පේන Back, Step count, Skip සහ 4-segment progress bar එක
class SetupStepHeader extends StatelessWidget {
  const SetupStepHeader({
    super.key,
    required this.step,
    required this.onBack,
    this.onSkip,
  });

  final int step; // 1 to 4
  final VoidCallback onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: onBack,
              style: IconButton.styleFrom(backgroundColor: c.surfaceContainerLow),
              icon: const Icon(Icons.arrow_back),
            ),
            Text('Step $step of 4', style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
            if (onSkip != null)
              TextButton(
                onPressed: onSkip,
                child: Text('Skip', style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
              )
            else
              const SizedBox(width: AppSpacing.gutterXl),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Container(
                height: AppSpacing.gutterXs,
                margin: EdgeInsets.only(right: i < 3 ? AppSpacing.gutterXs : 0),
                decoration: BoxDecoration(
                  color: i < step ? c.primary : c.outlineVariant,
                  borderRadius: AppRadius.borderFull,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}