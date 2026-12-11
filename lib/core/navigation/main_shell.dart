import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

/// Responsive bottom-nav shell for Fan routes.
/// - Mobile (<600px): bottom NavigationBar
/// - Tablet/Desktop (>=600px): NavigationRail on left
class MainShell extends StatelessWidget {
  final String currentPath;
  final Widget child;
  const MainShell({
    super.key,
    required this.currentPath,
    required this.child,
  });

  static const _routes = [
    '/home',
    '/football',
    '/explore',
    '/community',
    '/profile',
  ];
  static const _labels = [
    'Home',
    'Football',
    'Explore',
    'Community',
    'Profile',
  ];
  static const _icons = [
    Icons.home_outlined,
    Icons.sports_soccer_outlined,
    Icons.explore_outlined,
    Icons.people_outline,
    Icons.person_outline,
  ];
  static const _selectedIcons = [
    Icons.home,
    Icons.sports_soccer,
    Icons.explore,
    Icons.people,
    Icons.person,
  ];

  int _indexForPath() {
    for (int i = 0; i < _routes.length; i++) {
      if (currentPath == _routes[i] ||
          currentPath.startsWith('${_routes[i]}/')) {
        return i;
      }
    }
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final idx = _indexForPath();
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return _buildWideLayout(context, idx);
        }
        return _buildMobileLayout(context, idx);
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context, int idx) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => _navigate(context, i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primarySoft,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: List.generate(_routes.length, (i) {
          return NavigationDestination(
            icon: Icon(_icons[i], color: AppColors.textTertiary, size: 24),
            selectedIcon: Icon(_selectedIcons[i], color: AppColors.primary, size: 26),
            label: _labels[i],
          );
        }),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context, int idx) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      body: Row(
        children: [
          Container(
            color: Colors.white,
            child: SafeArea(
              child: NavigationRail(
                selectedIndex: idx,
                onDestinationSelected: (i) => _navigate(context, i),
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.white,
                indicatorColor: AppColors.primarySoft,
                groupAlignment: -0.6,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.sports_soccer,
                        color: Colors.white, size: 24),
                  ),
                ),
                destinations: List.generate(_routes.length, (i) {
                  final selected = i == idx;
                  return NavigationRailDestination(
                    icon: Icon(_icons[i],
                        color: AppColors.textTertiary, size: 22),
                    selectedIcon: Icon(_selectedIcons[i],
                        color: AppColors.primary, size: 24),
                    label: Text(
                      _labels[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            selected ? FontWeight.w900 : FontWeight.w600,
                        color: selected ? AppColors.primary : AppColors.ink,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(child: child),
        ],
      ),
    );
  }
}