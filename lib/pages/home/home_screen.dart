import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/data/profile_data.dart';
import 'package:kussiya/pages/account/account_screen.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/logo.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:kussiya/widget/ad_banner_card.dart';
import 'package:kussiya/widget/cook_today_card.dart';
import 'package:kussiya/widget/grocery_list_card.dart';
import 'package:kussiya/widget/home_greeting.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onSignOut, required this.onSwitchTab});

  final VoidCallback onSignOut;
  final void Function(int tabIndex) onSwitchTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _groceryItems = [
    (name: 'Red onions', qty: '500g', done: false),
    (name: 'Fresh coriander', qty: '1 bunch', done: false),
    (name: 'Basmati rice', qty: '2kg', done: true),
  ];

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
    final toBuyCount = _groceryItems.where((i) => !i.done).length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface.withValues(alpha: 0.0),
     flexibleSpace: ClipRect(
       child: BackdropFilter(
         filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
         child: ColoredBox(color: c.surface.withValues(alpha: 0.75)),
       ),
     ),
        titleSpacing: AppSpacing.pageMargin,
        title: Row(
          children: [
          /*  CircleAvatar(
              radius: AppSpacing.gutterMd,
              backgroundColor: c.secondaryContainer,
              foregroundColor: c.primary,
              child: const Icon(Icons.eco),
            ),*/
            const SizedBox(width: AppSpacing.gutterSm),
           // Text('Kussiya', style: t.headlineMedium?.copyWith(color: c.onSurface)),
           Logo2()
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          /*  Image.network(
          'https://i.pinimg.com/736x/41/f3/51/41f35194b2fcfdb40dc9a79c242e0b8b.jpg?auto=compress&cs=tinysrgb&w=720',
          fit: BoxFit.cover,
        ),*/
        ColoredBox(color: c.surface.withValues(alpha: 0.5)),
          ListView(
            padding: const EdgeInsets.all(AppSpacing.pageMargin),
            children: [
              HomeGreeting(firstName: firstName, kitchenCount: 18, toBuyCount: toBuyCount),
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
              CookTodayCard(
                title: 'Coconut Chicken Curry',
                prepMinutes: 25,
                matchedItemsCount: 6,
                onSeeAll: () => widget.onSwitchTab(2),
                onOpenRecipe: () => widget.onSwitchTab(2),
                imageUrl:
                    'https://images.pexels.com/photos/5938/food-salad-healthy-lunch.jpg?auto=compress&cs=tinysrgb&w=720',
              ),
              const SizedBox(height: AppSpacing.section),
              GroceryListCard(
                items: _groceryItems,
                onToggle: (i, done) => setState(() {
                  final item = _groceryItems[i];
                  _groceryItems[i] = (name: item.name, qty: item.qty, done: done);
                }),
                onViewAll: () => widget.onSwitchTab(3),
              ),
              const SizedBox(height: AppSpacing.section),
              const AdBannerCard(title: 'Fresh Organic Produce Box'),
            ],
          ),
        ],
      ),
    );
  }
}