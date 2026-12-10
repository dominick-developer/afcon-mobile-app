import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_repository.dart';

class CountryDetailsScreen extends StatefulWidget {
  final String isoCode;
  const CountryDetailsScreen({super.key, required this.isoCode});
  @override
  State<CountryDetailsScreen> createState() => _S();
}

class _S extends State<CountryDetailsScreen> {
  late Future<CountryDetail> _future;
  @override
  void initState() { super.initState(); _future = TourismRepository().getCountryDetails(widget.isoCode); }

  String _flag(String iso) => switch (iso.toUpperCase()) {
    'TZ' => '🇹🇿', 'KE' => '🇰🇪', 'UG' => '🇺🇬', _ => '🌍',
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: Text('${_flag(widget.isoCode)} ${widget.isoCode}')),
    body: FutureBuilder<CountryDetail>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) {
          return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
        }
        final country = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Column(
                children: [
                  Text(_flag(country.isoCode), style: const TextStyle(fontSize: 64)),
                  Text(country.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text('Currency: ${country.currency}', style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _section(c, '🏝️ Destinations', country.destinations.length, () => c.push('/explore'),
              country.destinations.take(3).map((d) => d.name).toList()),
            _section(c, '🏪 Businesses', country.businesses.length, () => c.push('/businesses'),
              country.businesses.take(3).map((b) => (b as Map)['name']?.toString() ?? 'Business').toList()),
            _section(c, '🎉 Events', country.events.length, () => c.push('/events'),
              country.events.take(3).map((e) => (e as Map)['name']?.toString() ?? 'Event').toList()),
            _section(c, '🧭 Tour Guides', country.guides.length, () => c.push('/tour-guides'),
              country.guides.take(3).map((g) => (g as Map)['name']?.toString() ?? 'Guide').toList()),
          ],
        );
      },
    ),
  );

  Widget _section(BuildContext c, String title, int count, VoidCallback onTap, List<String> previews) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceLight),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary))),
                      Text('$count', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                    ],
                  ),
                  if (previews.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ...previews.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text('• $p', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    )),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
