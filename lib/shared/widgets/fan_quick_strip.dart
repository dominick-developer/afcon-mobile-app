import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

class FanQuickStrip extends StatelessWidget {
  const FanQuickStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          _QuickTile(
            icon: Icons.sports_soccer,
            label: 'Football',
            color: AppColors.green,
            onTap: () => context.go('/football'),
          ),
          const SizedBox(width: 8),
          _QuickTile(
            icon: Icons.explore_outlined,
            label: 'Explore',
            color: AppColors.accent,
            onTap: () => context.go('/explore'),
          ),
          const SizedBox(width: 8),
          _QuickTile(
            icon: Icons.people_outline,
            label: 'Community',
            color: AppColors.violet,
            onTap: () => context.go('/community'),
          ),
          const SizedBox(width: 8),
          _QuickTile(
            icon: Icons.storefront_outlined,
            label: 'Business',
            color: AppColors.gold,
            onTap: () => context.push('/businesses'),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}