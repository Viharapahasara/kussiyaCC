import 'package:flutter/material.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/frosted_app_bar.dart';
import 'package:kussiya/widget/kitchen_widget/item_usage_dialog.dart';
import 'package:kussiya/widget/kitchen_widget/kitchen_item_card.dart';
import 'package:provider/provider.dart';

class CategoryItemsScreen extends StatelessWidget {
  const CategoryItemsScreen({super.key, required this.category});

  final String category;

  void _showAddItemSheet(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();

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
            Text('Add to $category', style: t.titleLarge?.copyWith(color: c.onSurface)),
            const SizedBox(height: AppSpacing.gutterMd),
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Item (e.g. Carrot or කැරට්)'),
            ),
            const SizedBox(height: AppSpacing.gutterSm),
            TextField(
              controller: qtyCtrl,
              decoration: const InputDecoration(hintText: 'Quantity (e.g. 500g)'),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            FilledButton(
              onPressed: () {
                context.read<PantryService>().addKitchenItem(nameCtrl.text, qtyCtrl.text, category);
                Navigator.pop(ctx);
              },
              child: const Text('Add item'),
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
    final items = context
        .watch<PantryService>()
        .kitchenItems
        .where((i) => i.category == category)
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: FrostedAppBar(
        title: Text(category),
        actions: [
          IconButton(
            onPressed: () => _showAddItemSheet(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Text(
                'No items in $category yet. Tap + to add.',
                style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              ),
            )
          : RefreshIndicator(
            onRefresh: () => context.read<PantryService>().refresh(),
            child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterMd,
                  AppSpacing.pageMargin,
                  AppSpacing.gutterXl,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  return KitchenItemCard(
                    item: item,
                    imageUrl: item.imageUrl,
                    onDelete: () => context.read<PantryService>().deleteKitchenItem(item.id),
                    onTap: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: c.surface,
                      builder: (_) => ItemUsageDialog(
                        item: item,
                        onApply: (delta) => context.read<PantryService>().adjustKitchenItemQty(item, delta),
                        onAddToGrocery: (usedQty) {
                          context.read<PantryService>().addGroceryItem(item.name, qty: usedQty);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${item.name} ($usedQty) added to Grocery list.')),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
          ),
    );
  }
}