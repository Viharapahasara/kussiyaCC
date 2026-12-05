import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/account/account_screen.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';

class KussiyaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const KussiyaAppBar({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;
    final photoUrl = profile?.photoUrl ?? user?.photoURL;

    return AppBar(
      backgroundColor: c.surface.withValues(alpha: 0.9),
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: ColoredBox(color: c.surface.withValues(alpha: 0.75)),
        ),
      ),
      titleSpacing: AppSpacing.pageMargin,
      title: Row(
        children: [
          CircleAvatar(
            radius: AppSpacing.gutterMd,
            backgroundColor: c.secondaryContainer,
            foregroundColor: c.primary,
            child: const Icon(Icons.eco),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Text('Kussiya', style: t.headlineMedium?.copyWith(color: c.onSurface)),
        ],
      ),
      actions: [
        ActionChip(
          avatar: const Icon(Icons.workspace_premium_outlined),
          label: const Text('Pro'),
          onPressed: () {},
        ),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AccountScreen(onSignOut: onSignOut)),
            ),
            child: CircleAvatar(
              radius: AppSpacing.gutterMd,
              backgroundColor: c.surfaceContainerLow,
              backgroundImage: ProfileData.imageFrom(photoUrl),
              child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
            ),
          ),
        ),
      ],
    );
  }
}