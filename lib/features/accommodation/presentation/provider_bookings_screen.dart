import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/accommodation_models.dart';
import '../data/accommodation_repository.dart';

class ProviderBookingsScreen extends StatefulWidget {
  final String businessId;
  const ProviderBookingsScreen({super.key, required this.businessId});
  @override
  State<ProviderBookingsScreen> createState() => _S();
}

class _S extends State<ProviderBookingsScreen> {
  late Future<List<Booking>> _future;
  @override
  void initState() { super.initState(); _future = AccommodationRepository().providerBookings(widget.businessId); }
  void _reload() => setState(() => _future = AccommodationRepository().providerBookings(widget.businessId));

  Future<void> _update(Booking b, String status) async {
    await AccommodationRepository().providerUpdateStatus(b.id, status);
    _reload();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Provider Bookings')),
    body: FutureBuilder<List<Booking>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna bookings bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final b = items[i];
            return Card(margin: const EdgeInsets.only(bottom: 12),
              child: Padding(padding: const EdgeInsets.all(12), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(b.accommodationName, style: const TextStyle(fontWeight: FontWeight.bold))),
                    Text(b.totalLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ]),
                  Text('${b.unitName} • ${b.guests} guests', style: const TextStyle(fontSize: 12)),
                  Text('${DateFormat("dd MMM").format(b.startDate)} → ${DateFormat("dd MMM yyyy").format(b.endDate)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.grey700)),
                  Text('Status: ${b.status}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: ['CONFIRMED', 'REJECTED', 'COMPLETED']
                    .map((s) => OutlinedButton(
                      onPressed: b.status == s ? null : () => _update(b, s),
                      child: Text(s, style: const TextStyle(fontSize: 10)),
                    )).toList()),
                ],
              )),
            );
          },
        );
      },
    ),
  );
}
