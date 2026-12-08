import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Satu tab pada bottom navigation.
class NavTab {
  const NavTab(this.path, this.label, this.icon);

  final String path;
  final String label;
  final IconData icon;
}

/// Kerangka halaman dengan bottom navigation. Dipakai oleh ketiga peran,
/// yang berbeda hanya daftar tab-nya.
class RoleShell extends StatelessWidget {
  const RoleShell({
    super.key,
    required this.navigationShell,
    required this.tabs,
  });

  final StatefulNavigationShell navigationShell;
  final List<NavTab> tabs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}