import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/account/account_screen.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/logo.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/ad_banner_card.dart';
import 'package:kussiya/widget/cook_today_card.dart';
import 'package:kussiya/widget/grocery_list_card.dart';
import 'package:kussiya/widget/home_greeting.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSignOut, required this.onSwitchTab});

  final VoidCallback onSignOut;
  final void Function(int tabIndex) onSwitchTab;

  void _openAccount(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AccountScreen(onSignOut: onSignOut)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = FirebaseAuth.instance.currentUser;
    final profile = context.watch<ProfileService>().profile;
    final pantry = context.watch<PantryService>();

    final firstName = (profile?.firstName.isNotEmpty == true)
        ? profile!.firstName
        : (user?.displayName?.split(' ').first ?? 'Chef');
    final photoUrl = profile?.photoUrl ?? user?.photoURL;

    final kitchenCount = pantry.kitchenItems.length;
    final toBuyCount = pantry.groceryItems.where((i) => !i.done).length;
    final previewItems = pantry.groceryItems
        .take(3)
        .map((i) => (name: i.name, qty: i.qty, done: i.done))
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: c.surface.withValues(alpha: 0.9),
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: ColoredBox(color: c.surface.withValues(alpha: 0.75)),
          ),
        ),
        titleSpacing: AppSpacing.pageMargin,
        title: Row(
          children: [
            const SizedBox(width: AppSpacing.gutterSm),
            Logo2(),
          ],
        ),
        actions: [
          ActionChip(
            avatar: const Icon(Icons.workspace_premium_outlined),
            label: const Text('Pro'),
            onPressed: () {},
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined)),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pageMargin),
            child: GestureDetector(
              onTap: () => _openAccount(context),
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: c.surface.withValues(alpha: 0.5)),
          ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              MediaQuery.paddingOf(context).top + kToolbarHeight + AppSpacing.gutterMd,
              AppSpacing.pageMargin,
              kBottomNavigationBarHeight + AppSpacing.gutterXl,
            ),
            children: [
              HomeGreeting(firstName: firstName, kitchenCount: kitchenCount, toBuyCount: toBuyCount),
              const SizedBox(height: AppSpacing.gutterLg),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onSwitchTab(1),
                      icon: const Icon(Icons.add),
                      label: const Text('Add item'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => onSwitchTab(2),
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
              CookTodayCard(
                title: 'Coconut Chicken Curry',
                prepMinutes: 25,
                matchedItemsCount: 6,
                onSeeAll: () => onSwitchTab(2),
                onOpenRecipe: () => onSwitchTab(2),
                imageUrl:
                    'https://images.pexels.com/photos/5938/food-salad-healthy-lunch.jpg?auto=compress&cs=tinysrgb&w=720',
              ),
              const SizedBox(height: AppSpacing.section),
              GroceryListCard(
                items: previewItems,
                onToggle: (i, done) {
                  final item = pantry.groceryItems[i];
                  pantry.toggleGrocery(item.id, done);
                },
                onViewAll: () => onSwitchTab(3),
              ),
              const SizedBox(height: AppSpacing.section),
              const AdBannerCard(title: 'Fresh Organic Produce Box'),
              const SizedBox(height: AppSpacing.section),
              
            ],
          ),
        ],
      ),
    );
  }
}