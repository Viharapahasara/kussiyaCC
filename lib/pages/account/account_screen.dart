import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/account/edit_profile_screen.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;

    final name = (profile?.fullName.isNotEmpty == true)
        ? profile!.fullName
        : (user?.displayName ?? 'Chef');
    final photoUrl = profile?.photoUrl ?? user?.photoURL;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
            child: ActionChip(
              avatar: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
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
                        radius: AppSpacing.gutterXl,
                        backgroundColor: c.surfaceContainerLow,
                        backgroundImage: ProfileData.imageFrom(photoUrl),
                        child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
                      ),
                      const SizedBox(width: AppSpacing.gutterMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(name, style: t.titleLarge?.copyWith(color: c.onSurface)),
                                ),
                                Chip(label: Text('Free', style: t.labelSmall?.copyWith(color: c.onSecondaryContainer))),
                              ],
                            ),
                            if (profile?.username.isNotEmpty == true)
                              Text('@${profile!.username}', style: t.labelMedium?.copyWith(color: c.primary)),
                            Text(user?.email ?? '', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (profile?.bio.isNotEmpty == true || (profile?.socialLinks.isNotEmpty == true)) ...[
                    const Divider(height: AppSpacing.gutterLg),
                    if (profile?.bio.isNotEmpty == true) ...[
                      Text('About me', style: t.labelSmall?.copyWith(color: c.onSurfaceVariant)),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(profile!.bio, style: t.bodySmall?.copyWith(color: c.onSurface)),
                    ],
                    if (profile?.socialLinks.isNotEmpty == true) ...[
                      const SizedBox(height: AppSpacing.gutterSm),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        children: profile!.socialLinks.keys
                            .map((platform) => Chip(label: Text(platform)))
                            .toList(),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.gutterMd, AppSpacing.gutterMd, AppSpacing.gutterMd, 0),
                  child: Text('Preferences', style: t.titleMedium?.copyWith(color: c.onSurface)),
                ),
                CheckboxListTile(
                  value: profile?.weeklyMealSuggestions ?? true,
                  title: Text('Weekly meal suggestions', style: t.bodyMedium?.copyWith(color: c.onSurface)),
                  onChanged: (v) {
                    if (profile == null) return;
                    context.read<ProfileService>().saveProfile(
                      profile.copyWith(weeklyMealSuggestions: v ?? true),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.workspace_premium_outlined),
            label: const Text('Upgrade Pro'),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onSignOut();
            },
            style: FilledButton.styleFrom(
              backgroundColor: c.errorContainer,
              foregroundColor: c.onErrorContainer,
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}