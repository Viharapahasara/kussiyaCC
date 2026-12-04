import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

class ComingSoonTab extends StatelessWidget {
  const ComingSoonTab({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: AppSpacing.gutterLg,
              backgroundColor: c.secondaryContainer,
              foregroundColor: c.primary,
              child: Icon(icon),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Text('$title coming soon', style: t.titleMedium?.copyWith(color: c.onSurface)),
          ],
        ),
      ),
    );
  }
}