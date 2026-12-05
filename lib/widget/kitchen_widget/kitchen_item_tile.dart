import 'package:flutter/material.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';

/// Swipe-to-delete + Tap කළාම usage/quantity edit කරන්න පුළුවන් Kitchen item row එක
class KitchenItemTile extends StatelessWidget {
  const KitchenItemTile({
    super.key,
    required this.item,
    required this.onDelete,
    required this.onUpdateQty,
    required this.onAddToGrocery,
  });

  final KitchenItem item;
  final VoidCallback onDelete;
  final void Function(String newQty) onUpdateQty;
  final VoidCallback onAddToGrocery;

  void _openEditSheet(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final qtyCtrl = TextEditingController(text: item.qty);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.gutterLg,
          AppSpacing.pageMargin,
          MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.gutterLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.name, style: t.titleLarge?.copyWith(color: c.onSurface)),
            Text(item.category, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.gutterMd),
            Text('Remaining quantity', style: t.labelMedium?.copyWith(color: c.onSurface)),
            const SizedBox(height: AppSpacing.gutterXs),
            TextField(
              controller: qtyCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'e.g. 250g'),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onAddToGrocery();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: c.secondaryContainer,
                      foregroundColor: c.onSecondaryContainer,
                    ),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Add to grocery'),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      onUpdateQty(qtyCtrl.text);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Update'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.gutterMd),
        color: c.errorContainer,
        child: Icon(Icons.delete_outline, color: c.onErrorContainer),
      ),
      child: ListTile(
        onTap: () => _openEditSheet(context),
        title: Text(item.name, style: t.titleMedium?.copyWith(color: c.onSurface)),
        subtitle: Text(item.category, style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterSm, vertical: AppSpacing.gutterXs),
          decoration: BoxDecoration(
            color: c.surfaceContainerLow,
            borderRadius: AppRadius.borderFull,
          ),
          child: Text(item.qty, style: AppTextStyles.monoSm.copyWith(color: c.onSurface)),
        ),
      ),
    );
  }
}