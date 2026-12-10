import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/config/app_config.dart';

class LanguageCountryScreen extends StatefulWidget {
  const LanguageCountryScreen({super.key});
  @override
  State<LanguageCountryScreen> createState() => _S();
}

class _S extends State<LanguageCountryScreen> {
  String _lang = 'sw';
  String _country = 'TZ';

  Future<void> _go() async {
    await AppPreferences.setLanguage(_lang);
    await AppPreferences.setCountry(_country);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        appBar: AppBar(title: const Text('Karibu')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Chagua Lugha',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...AppConfig.languageNames.entries.map((e) => RadioListTile<String>(
                    value: e.key, groupValue: _lang,
                    onChanged: (v) => setState(() => _lang = v!),
                    title: Text(e.value),
                    activeColor: AppColors.primary,
                  )),
              const SizedBox(height: 32),
              const Text('Chagua Nchi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ...AppConfig.countries.entries.map((e) => RadioListTile<String>(
                    value: e.key, groupValue: _country,
                    onChanged: (v) => setState(() => _country = v!),
                    title: Text('${e.value['flag']} ${e.value['name']}'),
                    subtitle: Text(e.value['currency']!),
                    activeColor: AppColors.primary,
                  )),
              const Spacer(),
              ElevatedButton(onPressed: _go, child: const Text('Endelea')),
            ],
          ),
        ),
      );
}
