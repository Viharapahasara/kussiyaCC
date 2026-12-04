import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

/// Account page එකේ Preferences toggle card එක
class ProfilePreferencesCard extends StatelessWidget {
  const ProfilePreferencesCard({
    super.key,
    required this.weeklyMealSuggestions,
    required this.onChanged,
  });

  final bool weeklyMealSuggestions;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutterMd, AppSpacing.gutterMd, AppSpacing.gutterMd, 0),
            child: Text('Preferences', style: t.titleMedium?.copyWith(color: c.onSurface)),
          ),
          CheckboxListTile(
            value: weeklyMealSuggestions,
            title: Text('Weekly meal suggestions', style: t.bodyMedium?.copyWith(color: c.onSurface)),
            onChanged: (v) => onChanged(v ?? true),
          ),
        ],
      ),
    );
  }
}