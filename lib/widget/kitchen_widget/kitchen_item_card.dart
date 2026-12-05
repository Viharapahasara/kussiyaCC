import 'package:flutter/material.dart';
import 'package:kussiya/services/image_engine_service.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';

class KitchenItemCard extends StatelessWidget {
  const KitchenItemCard({
    super.key,
    required this.item,
    this.imageUrl,
    required this.onTap,
    required this.onDelete,
  });

  final KitchenItem item;
  final String? imageUrl;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gutterSm),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSpacing.gutterMd),
          decoration: BoxDecoration(color: c.errorContainer, borderRadius: AppRadius.borderLg),
          child: Icon(Icons.delete_outline, color: c.onErrorContainer),
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg, side: BorderSide.none),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 88,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FutureBuilder<String?>(
                    future: imageUrl != null
                        ? Future.value(imageUrl)
                        : ImageEngineService.instance.findImageUrl(item.name),
                    builder: (context, snap) {
                      final url = snap.data;
                      return Container(
                        color: c.surfaceContainerLowest,
                        child: url != null
                            ? Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox())
                            : const SizedBox(),
                      );
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterMd),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          c.surfaceContainerLowest.withValues(alpha: 0.92),
                          c.surfaceContainerLowest.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.name, style: t.titleLarge?.copyWith(color: c.onSurface)),
                        Chip(
                          label: Text(item.qty, style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}