import 'package:flutter/material.dart';
import 'package:kussiya/pages/kitchen/category_items_screen.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/kitchen_widget/kitchen_category_card.dart';
import 'package:kussiya/widget/kussiya_app_bar.dart';
import 'package:provider/provider.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  void _showAddCategorySheet(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final ctrl = TextEditingController();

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
            Text('New category', style: t.titleLarge?.copyWith(color: c.onSurface)),
            const SizedBox(height: AppSpacing.gutterMd),
            TextField(
              controller: ctrl,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Seafood or පළතුරු'),
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            FilledButton(
              onPressed: () {
                context.read<PantryService>().addCategory(ctrl.text);
                Navigator.pop(ctx);
              },
              child: const Text('Create category'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteCategory(BuildContext context, KitchenCategory cat) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${cat.name}?'),
        content: const Text('This will also remove all items inside this category.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              context.read<PantryService>().deleteCategory(cat.id, cat.name);
              Navigator.pop(ctx);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final pantry = context.watch<PantryService>();
    final categories = {
      ...PantryService.defaultCategories,
      ...pantry.customCategories.map((e) => e.name),
    }.toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: KussiyaAppBar(onSignOut: onSignOut),
      body: RefreshIndicator(
        onRefresh: () => context.read<PantryService>().refresh(),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterMd,
            AppSpacing.pageMargin,
            kBottomNavigationBarHeight + AppSpacing.gutterXl,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Kitchen', style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
                    Text('${pantry.kitchenItems.length} items at home', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                  ],
                ),
                IconButton(
                  onPressed: () => _showAddCategorySheet(context),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          //  const SizedBox(height: AppSpacing.gutterMd),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.gutterSm,
                mainAxisSpacing: AppSpacing.gutterSm,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, i) {
                final cat = categories[i];
                final custom = pantry.customCategories.where((e) => e.name == cat).firstOrNull;
                final count = pantry.kitchenItems.where((item) => item.category == cat).length;
        
                return KitchenCategoryCard(
                  name: cat,
                  itemCount: count,
                  imageUrl: custom?.imageUrl,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CategoryItemsScreen(category: cat)),
                  ),
                  onLongPress: custom != null ? () => _confirmDeleteCategory(context, custom) : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}