import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSignOut, ProfileData? profile});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;

    final photoUrl = profile?.photoUrl ?? user?.photoURL;
    final displayName = (profile?.fullName.isNotEmpty == true)
        ? profile!.fullName
        : (user?.displayName ?? 'Chef');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen'),
        actions: [
          IconButton(
            tooltip: 'Refresh profile',
            onPressed: user == null
                ? null
                : () => context.read<ProfileService>().loadOrCreateUser(user),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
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
                          backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                        ),
                        const SizedBox(width: AppSpacing.gutterMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(displayName, style: t.titleLarge?.copyWith(color: c.onSurface)),
                              Text(
                                user?.email ?? 'No email',
                                style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.gutterLg),
                    _InfoRow(label: 'First name', value: profile?.firstName),
                    _InfoRow(label: 'Last name', value: profile?.lastName),
                    _InfoRow(
                      label: 'Username',
                      value: (profile?.username.isNotEmpty == true) ? '@${profile!.username}' : null,
                    ),
                    _InfoRow(label: 'Age', value: profile?.age?.toString()),
                    _InfoRow(label: 'About me', value: profile?.bio),
                  ],
                ),
              ),
            ),
            const Spacer(),
            FilledButton(onPressed: onSignOut, child: const Text('Sign out')),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final text = (value != null && value!.trim().isNotEmpty) ? value! : 'Not set';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(text, style: t.bodyMedium?.copyWith(color: c.onSurface)),
          ),
        ],
      ),
    );
  }
}