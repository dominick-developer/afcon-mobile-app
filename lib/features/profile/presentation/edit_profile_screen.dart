import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/preferences.dart';
import '../../authentication/data/auth_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _S();
}

class _S extends State<EditProfileScreen> {
  final _nameCtrl = TextEditingController(text: 'Test User');
  final _phoneCtrl = TextEditingController();
  String _country = 'TZ';
  String _language = 'sw';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final c = await AppPreferences.getCountry();
    final l = await AppPreferences.getLanguage();
    if (mounted) {
      setState(() {
        if (c != null) _country = c;
        if (l != null) _language = l;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await AppPreferences.setCountry(_country);
      await AppPreferences.setLanguage(_language);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile imehifadhiwa')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
 body: ListView(
  padding: const EdgeInsets.all(20),
  children: [
    // Fan Preferences shortcut
    ListTile(
      leading: const Icon(Icons.tune, color: AppColors.green),
      title: const Text(
        'Fan Preferences',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: const Text('Language, teams, interests'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/fan/preferences'),
    ),
    const SizedBox(height: 12),
    // Avatar
    Center(
      child: Stack(
        children: [
          Container(
                  width: 100, height: 100,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, color: AppColors.bgDark, size: 50),
                ),
                Positioned(
                  right: 0, bottom: 0,
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bgDark, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, color: AppColors.bgDark, size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text('Bonyeza kubadilisha picha',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
          ),
          const SizedBox(height: 32),

          _label('JINA KAMILI'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              hintText: 'Jina lako',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.textTertiary),
            ),
          ),
          const SizedBox(height: 20),

          _label('SIMU'),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '+255...',
              prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textTertiary),
            ),
          ),
          const SizedBox(height: 20),

          _label('NCHI'),
          const SizedBox(height: 8),
          _selector(
            icon: Icons.public,
            value: _country,
            items: const {'TZ': '🇹🇿 Tanzania', 'KE': '🇰🇪 Kenya', 'UG': '🇺🇬 Uganda'},
            onChanged: (v) => setState(() => _country = v!),
          ),
          const SizedBox(height: 20),

          _label('LUGHA'),
          const SizedBox(height: 8),
          _selector(
            icon: Icons.language,
            value: _language,
            items: const {'sw': 'Kiswahili', 'en': 'English'},
            onChanged: (v) => setState(() => _language = v!),
          ),
          const SizedBox(height: 40),

          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bgDark))
              : const Text('HIFADHI'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      color: AppColors.textTertiary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
    ),
  );

  Widget _selector({
    required IconData icon,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textTertiary),
          items: items.entries.map((e) => DropdownMenuItem(
            value: e.key,
            child: Row(
              children: [
                Icon(icon, color: AppColors.textTertiary, size: 20),
                const SizedBox(width: 12),
                Text(e.value, style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}