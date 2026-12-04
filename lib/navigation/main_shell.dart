import 'package:flutter/material.dart';
import 'package:kussiya/pages/home/home_screen.dart';
import 'package:kussiya/pages/home_screen.dart' hide HomeScreen;
import 'package:kussiya/pages/placeholders/coming_soon_tab.dart';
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

  void _goToTab(int tab) => setState(() => _index = tab);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    // IndexedStack නිසා tab මාරු වෙද්දී pages rebuild නොවී state එක රැඳෙනවා
    final pages = [
      HomeScreen(onSignOut: widget.onSignOut, onSwitchTab: _goToTab),
      const ComingSoonTab(title: 'Kitchen', icon: Icons.kitchen_outlined),
      const ComingSoonTab(title: 'AI Chef', icon: Icons.auto_awesome_outlined),
      const ComingSoonTab(title: 'Grocery list', icon: Icons.shopping_cart_outlined),
      const ComingSoonTab(title: 'Community', icon: Icons.groups_outlined),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        backgroundColor: c.surfaceContainerLowest,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.kitchen_outlined), selectedIcon: Icon(Icons.kitchen), label: 'Kitchen'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI Chef'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Grocery'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Community'),
        ],
      ),
    );
  }
}