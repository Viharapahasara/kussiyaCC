import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

/// Full-bleed image + ඉහළට smooth විදියට spread වෙන blur scrim එකක් තියෙන Cook today card එක
class CookTodayCard extends StatelessWidget {
  const CookTodayCard({
    super.key,
    required this.title,
    required this.prepMinutes,
    required this.matchedItemsCount,
    this.imageUrl,
    required this.onSeeAll,
    required this.onOpenRecipe,
  });

  final String title;
  final int prepMinutes;
  final int matchedItemsCount;
  final String? imageUrl;
  final VoidCallback onSeeAll;
  final VoidCallback onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Cook today',
              style: t.headlineMedium?.copyWith(color: c.onSurface),
            ),
            TextButton(onPressed: onSeeAll, child: const Text('See all')),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onOpenRecipe,
            child: AspectRatio(
              aspectRatio: 5 / 4, // Card height එක වැඩි කළා
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Full card background image
                  Container(
                    color: c.surfaceContainerLow,
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.restaurant_outlined,
                              color: c.onSurfaceVariant,
                              size: AppSpacing.gutterXl,
                            ),
                          )
                        : Icon(
                            Icons.restaurant_outlined,
                            color: c.onSurfaceVariant,
                            size: AppSpacing.gutterXl,
                          ),
                  ),

                  // 2. Blur එක කැපෙන්නේ නැතුව ඉහළට smooth fade වෙන්න ShaderMask + BackdropFilter
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    top: 0,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.15, 0.55, 1.0],
                        colors: [
                          c.surface.withValues(alpha: 0.0),
                          c.surface.withValues(alpha: 0.85),
                          c.surface,
                        ],
                      ).createShader(rect),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0.35, 0.75, 1.0],
                              colors: [
                                c.surface.withValues(alpha: 0.0),
                                c.surface.withValues(alpha: 0.75),
                                c.surface.withValues(alpha: 0.96),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Blur වුණු යට කොටසේ Details + Button
                  Positioned(
                    left: AppSpacing.gutterMd,
                    right: AppSpacing.gutterMd,
                    bottom: AppSpacing.gutterMd,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: t.titleLarge?.copyWith(
                                  color: c.onSurface,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterXs),
                              Text(
                                '$prepMinutes min · Uses $matchedItemsCount kitchen items',
                                style: t.bodySmall?.copyWith(
                                  color: c.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        IconButton(
                          onPressed: onOpenRecipe,
                          style: IconButton.styleFrom(
                            backgroundColor: c.primary,
                            foregroundColor: c.onPrimary,
                          ),
                          icon: const Icon(Icons.arrow_forward),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
