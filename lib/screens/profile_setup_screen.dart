import 'package:flutter/material.dart';
import 'package:kussiya/services/auth_service.dart';
import 'package:kussiya/theme/theme.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your profile'),
        actions: [
          TextButton(
            onPressed: () => AuthService.instance.signOut(),
            child: const Text('Sign out'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tell us a bit about your kitchen',
              style: t.titleMedium?.copyWith(color: c.onSurface),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            const TextField(decoration: InputDecoration(hintText: 'Display name')),
            const SizedBox(height: AppSpacing.gutterMd),
            const TextField(decoration: InputDecoration(hintText: 'Household size (e.g. 4)')),
            const SizedBox(height: AppSpacing.gutterLg),
            FilledButton(
              onPressed: () {
                // Profile data save කරලා Home (Kitchen) එකට යවන්න
              },
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}