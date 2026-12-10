import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/accommodation_models.dart';
import '../data/accommodation_repository.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});
  @override
  State<MyBookingsScreen> createState() => _S();
}

class _S extends State<MyBookingsScreen> {
  late Future<List<Booking>> _future;
  @override
  void initState() { super.initState(); _future = AccommodationRepository().myBookings(); }

  Color _statusColor(String s) => switch (s) {
    'CONFIRMED' => AppColors.success,
    'PENDING' => AppColors.warning,
    'REJECTED' => AppColors.error,
    'CANCELLED' => AppColors.grey400,
    'COMPLETED' => AppColors.primary,
    _ => AppColors.grey700,
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Bookings')),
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
                    Chip(label: Text(b.status, style: TextStyle(color: _statusColor(b.status), fontSize: 11)),
                      backgroundColor: _statusColor(b.status).withValues(alpha: 0.1)),
                  ]),
                  Text('${b.unitName} • ${b.guests} guests', style: const TextStyle(color: AppColors.grey700)),
                  Text('${DateFormat("dd MMM").format(b.startDate)} → ${DateFormat("dd MMM yyyy").format(b.endDate)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                  Text(b.totalLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              )),
            );
          },
        );
      },
    ),
  );
}
