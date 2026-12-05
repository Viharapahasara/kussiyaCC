import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/kussiya_app_bar.dart';
import 'package:provider/provider.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final _itemCtrl = TextEditingController();

  @override
  void dispose() {
    _itemCtrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_itemCtrl.text.trim().isEmpty) return;
    await context.read<PantryService>().addGroceryItem(_itemCtrl.text);
    _itemCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final all = context.watch<PantryService>().groceryItems;
    final toBuy = all.where((i) => !i.done).toList();
    final inBasket = all.where((i) => i.done).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: KussiyaAppBar(onSignOut: widget.onSignOut),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1771044682184-1b60ace4a7fa?q=80&w=687&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=NHwxMjA3fDA%3D?auto=compress&cs=tinysrgb&w=720',
            fit: BoxFit.cover,
          ),
          ClipRect(
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
    child: const SizedBox.expand(),
  ),
),
          ColoredBox(color: c.surface.withValues(alpha: 0.5)),
          ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              kBottomNavigationBarHeight + AppSpacing.gutterXl,
            ),
            children: [
              Text('Grocery list', style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface)),
              Text(
                'Supermarket to-do · ${inBasket.length} of ${all.length} picked up',
                style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              Card(
                color: c.surfaceContainerLow.withValues(alpha: 0.6),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.gutterXs),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _itemCtrl,
                          onSubmitted: (_) => _add(),
                          decoration: const InputDecoration(
                            hintText: 'Add item to buy (e.g. Milk 1L)...',
                            fillColor: Colors.transparent,
                          ),
                        ),
                      ),
                      IconButton(onPressed: _add, icon: const Icon(Icons.add)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              Text('To buy (${toBuy.length})', style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.gutterSm),
              Card(
                color: c.surfaceContainerLow.withValues(alpha: 0.6),
                child: toBuy.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(AppSpacing.gutterMd),
                        child: Text('Nothing left to buy.', style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant)),
                      )
                    : Column(
                        children: toBuy.map((item) {
                          return CheckboxListTile(
                            value: false,
                            onChanged: (v) => context.read<PantryService>().toggleGrocery(item.id, v ?? true),
                            title: Text(item.name, style: t.bodyMedium?.copyWith(color: c.onSurface)),
                            secondary: Text(item.qty, style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        }).toList(),
                      ),
              ),
              if (inBasket.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.gutterLg),
                Text('In basket (${inBasket.length})', style: t.labelMedium?.copyWith(color: c.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.gutterSm),
                Card(
                  color: c.surfaceContainerLow.withValues(alpha: 0.6),
                  child: Column(
                    children: inBasket.map((item) {
                      return CheckboxListTile(
                        value: true,
                        onChanged: (v) => context.read<PantryService>().toggleGrocery(item.id, v ?? false),
                        title: Text(
                          item.name,
                          style: t.bodyMedium?.copyWith(
                            color: c.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        secondary: Text(item.qty, style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
                        controlAffinity: ListTileControlAffinity.leading,
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                FilledButton(
                  onPressed: () => context.read<PantryService>().moveBoughtToKitchen(),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondaryContainer.withValues(alpha: 0.8),
                    foregroundColor: c.onSecondaryContainer,
                  ),
                  child: const Text('Move bought items to Kitchen'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}