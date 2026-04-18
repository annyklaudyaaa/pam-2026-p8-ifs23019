// lib/shared/widgets/bottom_nav_widget.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_constants.dart';

class BottomNavWidget extends StatelessWidget {
  const BottomNavWidget({super.key});

  static const _items = [
    _NavItem(RouteConstants.home, 'Home', Icons.home_outlined, Icons.home_rounded),
    _NavItem(RouteConstants.todos, 'Tugas', Icons.task_outlined, Icons.task_rounded),
    _NavItem(RouteConstants.profile, 'Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final location = GoRouterState.of(context).matchedLocation;

    // Warna tema premium (Indigo & Violet)
    const Color primaryIndigo = Color(0xFF1A1C2E);
    const Color accentViolet = Color(0xFF7C4DFF);

    int selectedIndex = 0;
    for (int i = 0; i < _items.length; i++) {
      if (location.startsWith(_items[i].route)) {
        selectedIndex = i;
        break;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: primaryIndigo, // Dasar indigo agar serasi dengan header
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              indicatorColor: accentViolet.withOpacity(0.2),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  );
                }
                return TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                );
              }),
            ),
            child: NavigationBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              selectedIndex: selectedIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                if (index != selectedIndex) {
                  context.go(_items[index].route);
                }
              },
              destinations: _items.map((item) {
                final isSelected = _items.indexOf(item) == selectedIndex;
                return NavigationDestination(
                  icon: Icon(
                    item.icon,
                    color: Colors.white.withOpacity(0.5),
                    size: 24,
                  ),
                  selectedIcon: Icon(
                    item.activeIcon,
                    color: accentViolet, // Icon aktif jadi ungu menyala
                    size: 26,
                  ),
                  label: item.label,
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.route, this.label, this.icon, this.activeIcon);

  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}