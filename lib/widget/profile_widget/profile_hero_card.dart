import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/theme/theme.dart';

/// CookTodayCard style එකට screen එකෙන් බාගයක් උස, full-bleed photo + blur scrim Profile Card එක
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.name,
    required this.email,
    required this.profile,
  });

  final String name;
  final String email;
  final ProfileData? profile;

  FaIconData _socialIcon(String platform) => switch (platform.toLowerCase()) {
    'instagram' => FontAwesomeIcons.instagram,
    'youtube' => FontAwesomeIcons.youtube,
    'tiktok' => FontAwesomeIcons.tiktok,
    'facebook' => FontAwesomeIcons.facebook,
    _ => FontAwesomeIcons.link,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final photoProvider = ProfileData.imageFrom(profile?.photoUrl);
    final socialEntries =
        (profile?.socialLinks.entries ?? const <MapEntry<String, String>>[])
            .where((e) => e.value.trim().isNotEmpty)
            .toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
        side: BorderSide.none,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.48,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Full card profile image
            Container(
              color: c.surfaceContainerLow,
              child: photoProvider != null
                  ? Image(image: photoProvider, fit: BoxFit.cover)
                  : Icon(
                      Icons.person_outline,
                      color: c.onSurfaceVariant,
                      size: AppSpacing.gutterXl,
                    ),
            ),

            // 2. ඉහළට smooth විදියට spread වෙන blur + gradient scrim එක
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.18, 0.55, 1.0],
                colors: [
                  c.surface.withValues(alpha: 0.0),
                  c.surface.withValues(alpha: 0.85),
                  c.surface,
                ],
              ).createShader(rect),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.18, 0.55, 1.0],
                      colors: [
                        c.surface.withValues(alpha: 0.0),
                        c.surface.withValues(alpha: 0.72),
                        c.surface.withValues(alpha: 0.96),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. උඩ දකුණු කෙළවරේ Free badge එක

            // 4. Blur වුණු යට කොටසේ Name, @username, About me, Social icons
            Positioned(
              left: AppSpacing.gutterMd,
              right: AppSpacing.gutterMd,
              bottom: AppSpacing.gutterMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: AppTextStyles.headlineLgMobile.copyWith(
                            color: c.onSurface,
                          ),
                        ),
                      ),
                      if (profile?.isPro == true) ...[
                        const SizedBox(width: AppSpacing.gutterXs),
                        Icon(Icons.verified, color: c.primary),
                      ],
                    ],
                  ),
                  if (profile?.username.isNotEmpty == true)
                    Text(
                      '@${profile!.username}',
                      style: t.labelLarge?.copyWith(color: c.primary),
                    ),
                  if (email.isNotEmpty)
                    Text(
                      email,
                      style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                    ),
                  if (profile?.bio.isNotEmpty == true) ...[
                    const SizedBox(height: AppSpacing.gutterSm),
                    Text(
                      profile!.bio,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium?.copyWith(color: c.onSurface),
                    ),
                  ],
                  // Link එකක් දාලා තියෙන social icons විතරක් පෙන්නනවා
                  if (socialEntries.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.gutterMd),
                    Wrap(
                      spacing: AppSpacing.gutterSm,
                      children: socialEntries.map((entry) {
                        return IconButton(
                          tooltip: entry.key,
                          style: IconButton.styleFrom(
                            backgroundColor: c.surfaceContainerLowest,
                            foregroundColor: c.onSurface,
                          ),
                          icon: FaIcon(
                            _socialIcon(entry.key),
                            size: AppSpacing.gutterMd,
                          ),
                          onPressed: () {
                            // TODO: url_launcher add කළාම entry.value URL එක open කරන්න
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${entry.key}: ${entry.value}'),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
