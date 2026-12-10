import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_repository.dart';

class TourGuidesScreen extends StatefulWidget {
  const TourGuidesScreen({super.key});
  @override
  State<TourGuidesScreen> createState() => _S();
}

class _S extends State<TourGuidesScreen> {
  late Future<List<TourGuide>> _future;
  @override
  void initState() { super.initState(); _future = TourismRepository().listTourGuides(); }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Tour Guides')),
    body: FutureBuilder<List<TourGuide>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
        final guides = snap.data ?? [];
        if (guides.isEmpty) return const Center(child: Text('Hakuna guides bado.', style: TextStyle(color: AppColors.textTertiary)));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: guides.length,
          itemBuilder: (_, i) {
            final g = guides[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => c.push('/tour-guides/${g.id}'),
                  borderRadius: BorderRadius.circular(20),
                  child: Row(
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                        child: Center(child: Text(g.name.isNotEmpty ? g.name[0].toUpperCase() : '?',
                          style: const TextStyle(color: AppColors.bgDark, fontWeight: FontWeight.bold, fontSize: 22))),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(g.name, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15))),
                                if (g.verificationStatus == 'verified') const Icon(Icons.verified, size: 16, color: AppColors.primary),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(g.languages.join(', '), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            Text(g.serviceAreas.take(2).join(', '), style: const TextStyle(color: AppColors.textTertiary, fontSize: 11)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
