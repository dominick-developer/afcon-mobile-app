import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/theme_mode_provider.dart';
import '../../authentication/data/auth_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark || (mode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final textColor = isDark ? AppColors.textPrimary : const Color(0xFF1A2236);
    final textSec = isDark ? AppColors.textSecondary : const Color(0xFF6B7280);
    final surfaceColor = isDark ? AppColors.surface : Colors.white;
    final borderColor = isDark ? AppColors.surfaceLight : const Color(0xFFE3E8F0);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // APPEARANCE
          _sectionTitle('MUONEKANO', textColor),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _themeTile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Premium dark theme (default)',
                  selected: mode == ThemeMode.dark,
                  onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.dark),
                  textColor: textColor,
                  textSec: textSec,
                  isLast: false,
                ),
                Divider(color: borderColor, height: 1),
                _themeTile(
                  icon: Icons.light_mode_outlined,
                  title: 'Light Mode',
                  subtitle: 'Bright and clean',
                  selected: mode == ThemeMode.light,
                  onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.light),
                  textColor: textColor,
                  textSec: textSec,
                  isLast: false,
                ),
                Divider(color: borderColor, height: 1),
                _themeTile(
                  icon: Icons.brightness_auto,
                  title: 'System',
                  subtitle: 'Follow device setting',
                  selected: mode == ThemeMode.system,
                  onTap: () => ref.read(themeModeProvider.notifier).setMode(ThemeMode.system),
                  textColor: textColor,
                  textSec: textSec,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // LANGUAGE
          _sectionTitle('LUGHA', textColor),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _simpleTile(
                  icon: Icons.language,
                  title: 'Kiswahili',
                  trailing: 'Default',
                  onTap: () {},
                  textColor: textColor,
                  textSec: textSec,
                  isLast: false,
                ),
                Divider(color: borderColor, height: 1),
                _simpleTile(
                  icon: Icons.language,
                  title: 'English',
                  trailing: 'Inakuja',
                  onTap: () {},
                  textColor: textColor,
                  textSec: textSec,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ACCOUNT
          _sectionTitle('AKAUNTI', textColor),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                _simpleTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  onTap: () => context.push('/profile/edit'),
                  textColor: textColor,
                  textSec: textSec,
                  isLast: false,
                ),
                Divider(color: borderColor, height: 1),
                _simpleTile(
                  icon: Icons.lock_outline,
                  title: 'Badilisha Password',
                  onTap: () {},
                  textColor: textColor,
                  textSec: textSec,
                  isLast: false,
                ),
                Divider(color: borderColor, height: 1),
                _simpleTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Faragha na Usalama',
                  onTap: () {},
                  textColor: textColor,
                  textSec: textSec,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // LOGOUT
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await AuthRepository().logout();
                if (context.mounted) context.go('/login');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Toka'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: color.withValues(alpha: 0.5),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _themeTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
    required Color textColor,
    required Color textSec,
    required bool isLast,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: selected ? AppColors.primary : textSec),
      title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: textSec, fontSize: 12)),
      trailing: Container(
        width: 24, height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.primary : Colors.transparent,
          border: Border.all(color: selected ? AppColors.primary : textSec, width: 2),
        ),
        child: selected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
      ),
    );
  }

  Widget _simpleTile({
    required IconData icon,
    required String title,
    String? trailing,
    required VoidCallback onTap,
    required Color textColor,
    required Color textSec,
    required bool isLast,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: textSec),
      title: Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null)
            Text(trailing, style: TextStyle(color: textSec, fontSize: 12)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_ios, size: 14, color: textSec),
        ],
      ),
    );
  }
}