import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/model/ad_banner_data.dart';
import 'package:kussiya/model/grocery_item.dart';
import 'package:kussiya/model/recipe_summary.dart';
import 'package:kussiya/pages/account/account_screen.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onSignOut,
    required this.onSwitchTab,
    this.todayPick,
    this.initialGroceryItems,
    this.adBanner,
    this.kitchenItemCount = 18,
  });

  final VoidCallback onSignOut;
  final void Function(int tabIndex) onSwitchTab;

  // පසුව Providers/Database වලින් data pass කරන්න පුළුවන් parameters
  final RecipeSummary? todayPick;
  final List<GroceryItem>? initialGroceryItems;
  final AdBannerData? adBanner;
  final int kitchenItemCount;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late RecipeSummary _todayPick;
  late List<GroceryItem> _groceryItems;
  late AdBannerData _adBanner;

  @override
  void initState() {
    super.initState();
    _todayPick = widget.todayPick ??
        const RecipeSummary(
          id: '1',
          title: 'Coconut Chicken Curry',
          prepMinutes: 25,
          matchedItemsCount: 6,
        );

    _groceryItems = List.of(
      widget.initialGroceryItems ??
          const [
            GroceryItem(id: '1', name: 'Red onions', quantity: '500g'),
            GroceryItem(id: '2', name: 'Fresh coriander', quantity: '1 bunch'),
            GroceryItem(id: '3', name: 'Basmati rice', quantity: '2kg', isDone: true),
          ],
    );

    _adBanner = widget.adBanner ?? const AdBannerData(title: 'Fresh Organic Produce Box');
  }

  void _openAccount() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AccountScreen(onSignOut: widget.onSignOut)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;

    final firstName = (profile?.firstName.isNotEmpty == true)
        ? profile!.firstName
        : (user?.displayName?.split(' ').first ?? 'Chef');
    final photoUrl = profile?.photoUrl ?? user?.photoURL;
    final toBuyCount = _groceryItems.where((i) => !i.isDone).length;

    return Scaffold(
      appBar: AppBar(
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
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
            child: GestureDetector(
              onTap: _openAccount,
              child: CircleAvatar(
                radius: AppSpacing.gutterMd,
                backgroundColor: c.surfaceContainerLow,
                backgroundImage: ProfileData.imageFrom(photoUrl),
                child: photoUrl == null ? Icon(Icons.person_outline, color: c.primary) : null,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Text(
            'Good morning, $firstName',
            style: AppTextStyles.headlineLgMobile.copyWith(color: c.onSurface),
          ),
          const SizedBox(height: AppSpacing.gutterXs),
          Text(
            '${widget.kitchenItemCount} items in kitchen · $toBuyCount items to buy',
            style: t.bodyMedium?.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.onSwitchTab(1),
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.onSwitchTab(2),
                  style: FilledButton.styleFrom(
                    backgroundColor: c.secondaryContainer,
                    foregroundColor: c.onSecondaryContainer,
                  ),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('AI Chef'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cook today', style: t.headlineMedium?.copyWith(color: c.onSurface)),
              TextButton(onPressed: () => widget.onSwitchTab(2), child: const Text('See all')),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.gutterSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.borderMd,
                    child: Container(
                      height: 160,
                      color: c.surfaceContainerLow,
                      child: _todayPick.imageUrl != null
                          ? Image.network(
                              _todayPick.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Icon(Icons.restaurant_outlined, color: c.onSurfaceVariant, size: AppSpacing.gutterXl),
                            )
                          : Icon(Icons.restaurant_outlined, color: c.onSurfaceVariant, size: AppSpacing.gutterXl),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterXs),
                    title: Text(_todayPick.title, style: t.titleLarge?.copyWith(color: c.onSurface)),
                    subtitle: Text(
                      '${_todayPick.prepMinutes} min · Uses ${_todayPick.matchedItemsCount} kitchen items',
                      style: t.bodySmall?.copyWith(color: c.onSurfaceVariant),
                    ),
                    trailing: IconButton(
                      onPressed: () => widget.onSwitchTab(2),
                      style: IconButton.styleFrom(backgroundColor: c.surfaceContainerLow),
                      icon: Icon(Icons.arrow_forward, color: c.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grocery list', style: t.headlineMedium?.copyWith(color: c.onSurface)),
              TextButton(
                onPressed: () => widget.onSwitchTab(3),
                child: Text('View all (${_groceryItems.length})'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          Card(
            child: Column(
              children: List.generate(_groceryItems.length, (i) {
                final item = _groceryItems[i];
                return CheckboxListTile(
                  value: item.isDone,
                  onChanged: (v) => setState(() {
                    _groceryItems[i] = item.copyWith(isDone: v ?? false);
                  }),
                  title: Text(
                    item.name,
                    style: t.bodyMedium?.copyWith(
                      color: item.isDone ? c.onSurfaceVariant : c.onSurface,
                      decoration: item.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  secondary: Text(item.quantity, style: AppTextStyles.monoSm.copyWith(color: c.onSurfaceVariant)),
                  controlAffinity: ListTileControlAffinity.leading,
                );
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          // TODO: පසුව google_mobile_ads BannerAd widget එක මෙතනට දාන්න (_adBanner.adUnitId පාවිච්චි කරලා)
          Container(
            padding: const EdgeInsets.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(color: c.surfaceContainerLow, borderRadius: AppRadius.borderLg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_adBanner.label, style: t.labelSmall?.copyWith(color: c.onSurfaceVariant)),
                      Text(_adBanner.title, style: t.titleMedium?.copyWith(color: c.onSurface)),
                    ],
                  ),
                ),
                Chip(label: Text(_adBanner.actionText, style: t.labelSmall?.copyWith(color: c.primary))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}