import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kussiya/pages/community/community_screen.dart';
import 'package:kussiya/pages/grocery/grocery_screen.dart';
import 'package:kussiya/pages/home/home_screen.dart';
import 'package:kussiya/pages/kitchen/kitchen_screen.dart';
import 'package:kussiya/pages/placeholders/coming_soon_tab.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';

/// App එකේ ප්‍රධාන Bottom Navigation Bar එක සහ Tabs 5 manage කරන shell එක
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    PantryService.instance.startListening();
   
  }

  void _goToTab(int tab) => setState(() => _index = tab);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    final pages = [
      HomeScreen(onSignOut: widget.onSignOut, onSwitchTab: _goToTab),
      KitchenScreen(onSignOut: widget.onSignOut),
      const ComingSoonTab(title: 'AI Chef', icon: Icons.auto_awesome_outlined),
      GroceryScreen(onSignOut: widget.onSignOut),
      CommunityScreen(onSignOut: widget.onSignOut),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goToTab,
            backgroundColor: c.surface.withValues(alpha: 0.75),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.kitchen_outlined), selectedIcon: Icon(Icons.kitchen), label: 'Kitchen'),
              NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI Chef'),
              NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Grocery'),
              NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Community'),
            ],
          ),
        ),
      ),
    );
  }
}