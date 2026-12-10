import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_repository.dart';

class GuideProfileScreen extends StatefulWidget {
  final String guideId;
  const GuideProfileScreen({super.key, required this.guideId});
  @override
  State<GuideProfileScreen> createState() => _S();
}

class _S extends State<GuideProfileScreen> {
  late Future<TourGuide> _future;
  @override
  void initState() { super.initState(); _future = TourismRepository().getTourGuide(widget.guideId); }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Guide Profile')),
    body: FutureBuilder<TourGuide>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}', style: const TextStyle(color: AppColors.textSecondary)));
        final g = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 96, height: 96,
                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                    child: Center(child: Text(g.name.isNotEmpty ? g.name[0].toUpperCase() : '?',
                      style: const TextStyle(color: AppColors.bgDark, fontSize: 40, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(g.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      if (g.verificationStatus == 'verified') ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.verified, color: AppColors.primary, size: 20),
                      ],
                    ],
                  ),
                  if (g.serviceAreas.isNotEmpty)
                    Text(g.serviceAreas.join(' · '), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (g.biography != null && g.biography!.isNotEmpty) ...[
              const Text('Kuhusu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(g.biography!, style: const TextStyle(height: 1.5, color: AppColors.textSecondary)),
              const SizedBox(height: 24),
            ],
            if (g.languages.isNotEmpty) ...[
              const Text('Lugha', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, children: g.languages.map((l) => Chip(label: Text(l))).toList()),
              const SizedBox(height: 24),
            ],
            if (g.contactPhone != null)
              Container(
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.surfaceLight)),
                child: ListTile(
                  leading: const Icon(Icons.phone, color: AppColors.primary),
                  title: Text(g.contactPhone!, style: const TextStyle(color: AppColors.textPrimary)),
                  subtitle: const Text('Simu', style: TextStyle(color: AppColors.textTertiary)),
                ),
              ),
          ],
        );
      },
    ),
  );
}
