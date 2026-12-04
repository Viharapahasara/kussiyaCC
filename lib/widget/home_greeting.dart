import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

/// Home page එකේ උඩින්ම පේන Greeting + Kitchen/Grocery count එක
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({
    super.key,
    required this.firstName,
    required this.kitchenCount,
    required this.toBuyCount,
  });

  final String firstName;
  final int kitchenCount;
  final int toBuyCount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good morning, $firstName',
          style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
        ),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          '$kitchenCount items in kitchen · $toBuyCount items to buy',
          style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        ),
      ],
    );
  }
}