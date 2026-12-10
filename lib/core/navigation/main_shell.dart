import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../theme/app_colors.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  final String currentPath;

  const MainShell({super.key, required this.child, required this.currentPath});

  int _indexFromPath(String path) {
    if (path.startsWith('/football')) return 1;
    if (path.startsWith('/explore') || path.startsWith('/countries') || path.startsWith('/tour-guides')) return 2;
    if (path.startsWith('/community')) return 3;
    if (path.startsWith('/profile') || path.startsWith('/settings')) return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go('/home'); break;
      case 1: context.go('/football'); break;
      case 2: context.go('/explore'); break;
      case 3: context.go('/community'); break;
      case 4: context.go('/profile'); break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
              blurRadius: 30,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: _indexFromPath(currentPath),
            onDestinationSelected: (i) => _onTap(context, i),
            height: 84,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(PhosphorIconsRegular.house, size: 30),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(PhosphorIconsFill.house, color: AppColors.primary, size: 28),
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(PhosphorIconsRegular.soccerBall, size: 30),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(PhosphorIconsFill.soccerBall, color: AppColors.primary, size: 28),
                ),
                label: 'Football',
              ),
              NavigationDestination(
                icon: Icon(PhosphorIconsRegular.compass, size: 30),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(PhosphorIconsFill.compass, color: AppColors.primary, size: 28),
                ),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(PhosphorIconsRegular.usersThree, size: 30),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(PhosphorIconsFill.usersThree, color: AppColors.primary, size: 28),
                ),
                label: 'Community',
              ),
              NavigationDestination(
                icon: Icon(PhosphorIconsRegular.userCircle, size: 30),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(PhosphorIconsFill.userCircle, color: AppColors.primary, size: 28),
                ),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
