import 'package:flutter/material.dart';
import 'package:kussiya/services/image_engine_service.dart';
import 'package:kussiya/theme/theme.dart';

class KitchenCategoryCard extends StatelessWidget {
  const KitchenCategoryCard({
    super.key,
    required this.name,
    required this.itemCount,
    this.imageUrl,
    required this.onTap,
    this.onLongPress,
  });

  final String name;
  final int itemCount;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder<String?>(
              future: imageUrl != null
                  ? Future.value(imageUrl)
                  : ImageEngineService.instance.findImageUrl(name),
              builder: (context, snap) {
                final url = snap.data;
                return Container(
                  color: c.surfaceContainerLow,
                  child: url != null
                      ? Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.kitchen_outlined, color: c.onSurfaceVariant, size: AppSpacing.gutterXl),
                        )
                      : Icon(Icons.kitchen_outlined, color: c.onSurfaceVariant, size: AppSpacing.gutterXl),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.surface.withValues(alpha: 0.0), c.surface.withValues(alpha: 0.9)],
                ),
              ),
            ),
            Positioned(
              left: AppSpacing.gutterMd,
              right: AppSpacing.gutterMd,
              bottom: AppSpacing.gutterMd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name, style: t.titleMedium?.copyWith(color: c.onSurface)),
                  Text('$itemCount items', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}