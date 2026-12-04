import 'package:flutter/material.dart';
import 'package:kussiya/theme/theme.dart';

/// Grocery list header එකයි Checkboxes card එකයි
class GroceryListCard extends StatelessWidget {
  const GroceryListCard({
    super.key,
    required this.items,
    required this.onToggle,
    required this.onViewAll,
  });

  final List<({String name, String qty, bool done})> items;
  final void Function(int index, bool done) onToggle;
  final VoidCallback onViewAll;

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
            Text('Grocery list', style: t.headlineMedium?.copyWith(color: c.onSurface)),
            TextButton(onPressed: onViewAll, child: Text('View all (${items.length})')),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Card(
          child: Column(
            children: List.generate(items.length, (i) {
              final item = items[i];
              return CheckboxListTile(
                value: item.done,
                onChanged: (v) => onToggle(i, v ?? false),
                title: Text(
                  item.name,
                  style: t.bodyMedium?.copyWith(
                    color: item.done ? c.onSurfaceVariant : c.onSurface,
                    decoration: item.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                secondary: Text(item.qty, style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),
          ),
        ),
      ],
    );
  }
}