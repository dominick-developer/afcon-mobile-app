import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/accommodation_models.dart';
import '../data/accommodation_repository.dart';

class AccommodationDetailsScreen extends StatefulWidget {
  final String accommodationId;
  const AccommodationDetailsScreen({super.key, required this.accommodationId});
  @override
  State<AccommodationDetailsScreen> createState() => _S();
}

class _S extends State<AccommodationDetailsScreen> {
  late Future<Accommodation> _future;
  @override
  void initState() { super.initState(); _future = AccommodationRepository().get(widget.accommodationId); }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Accommodation')),
    body: FutureBuilder<Accommodation>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final a = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(height: 180,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.hotel, size: 80, color: AppColors.primary)),
            const SizedBox(height: 16),
            Text(a.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(a.businessName, style: const TextStyle(color: AppColors.grey700)),
            if (a.address != null) Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                const Icon(Icons.place, size: 14, color: AppColors.grey700),
                const SizedBox(width: 4),
                Expanded(child: Text(a.address!, style: const TextStyle(color: AppColors.grey700, fontSize: 12))),
              ]),
            ),
            if (a.description != null) ...[
              const SizedBox(height: 16),
              Text(a.description!),
            ],
            const SizedBox(height: 24),
            const Text('Chagua aina ya chumba', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...a.units.map((u) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(padding: const EdgeInsets.all(12), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.unitName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('Capacity: ${u.capacity} guests', style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                  Text(u.priceLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => c.go('/accommodations/${a.id}/book/${u.id}'),
                      child: const Text('Weka Booking'),
                    ),
                  ),
                ],
              )),
            )),
          ],
        );
      },
    ),
  );
}
