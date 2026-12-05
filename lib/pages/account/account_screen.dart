import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/pages/account/edit_profile_screen.dart';
import 'package:kussiya/pages/community/user_posts_screen.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/ad_banner_card.dart';
import 'package:kussiya/widget/frosted_app_bar.dart';
import 'package:kussiya/widget/profile_widget/profile_hero_card.dart';
import 'package:kussiya/widget/profile_widget/profile_preferences_card.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;

    final name = (profile?.fullName.isNotEmpty == true)
        ? profile!.fullName
        : (user?.displayName ?? 'Chef');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FrostedAppBar(
        title: const Text('Account'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
            child: ActionChip(
              avatar: const Icon(Icons.edit_outlined),
              label: const Text('Edit'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ProfileHeroCard(
            name: name,
            email: user?.email ?? '',
            profile: profile,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              AppSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: user == null
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => UserPostsScreen(
                                userId: user.uid,
                                userName: 'My recipes',
                              ),
                            ),
                          ),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondaryContainer,
                    foregroundColor: c.onSecondaryContainer,
                  ),
                  icon: const Icon(Icons.grid_view),
                  label: const Text('My recipes & stats'),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                ProfilePreferencesCard(
                  weeklyMealSuggestions: profile?.weeklyMealSuggestions ?? true,
                  onChanged: (val) {
                    if (profile == null) return;
                    context.read<ProfileService>().saveProfile(
                      profile.copyWith(weeklyMealSuggestions: val),
                    );
                  },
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
                const SizedBox(height: AppSpacing.gutterLg),
                const AdBannerCard(title: 'Fresh Organic Produce Box'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
