import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../authentication/data/auth_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Profile'),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => c.push('/settings'),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                width: 80, height: 80,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                child: const Icon(Icons.person, color: AppColors.bgDark, size: 40),
              ),
              const SizedBox(height: 12),
              const Text('Test User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const Text('test@example.com', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => c.push('/profile/edit'),
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _tile(Icons.receipt_long, 'My Orders', () => c.push('/marketplace/orders')),
        _tile(Icons.hotel, 'My Bookings', () => c.push('/bookings/me')),
        _tile(Icons.shopping_cart, 'My Cart', () => c.push('/marketplace/cart')),
        _tile(Icons.favorite, 'Saved Places', () => c.push('/explore/saved')),
        _tile(Icons.event, 'My Events', () => c.push('/events/me')),
        _tile(Icons.settings, 'Settings', () => c.push('/settings')),
        _tile(Icons.help_outline, 'Help Centre', () {}),
        _tile(Icons.info_outline, 'About', () {}),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () async {
            await AuthRepository().logout();
            if (c.mounted) c.go('/login');
          },
          icon: const Icon(Icons.logout),
          label: const Text('Toka'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
        ),
      ],
    ),
  );

  Widget _tile(IconData icon, String label, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}