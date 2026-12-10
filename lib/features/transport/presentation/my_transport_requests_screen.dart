import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/transport_models.dart';
import '../data/transport_repository.dart';

class MyTransportRequestsScreen extends StatefulWidget {
  const MyTransportRequestsScreen({super.key});
  @override
  State<MyTransportRequestsScreen> createState() => _S();
}

class _S extends State<MyTransportRequestsScreen> {
  late Future<List<TransportRequest>> _future;
  @override
  void initState() { super.initState(); _future = TransportRepository().myRequests(); }

  Color _statusColor(String s) => switch (s) {
    'ACCEPTED' => AppColors.success,
    'PENDING' => AppColors.warning,
    'IN_PROGRESS' => AppColors.primary,
    'COMPLETED' => AppColors.success,
    'CANCELLED' => AppColors.grey400,
    'REJECTED' => AppColors.error,
    _ => AppColors.grey700,
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Transport Requests')),
    body: FutureBuilder<List<TransportRequest>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna requests bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final r = items[i];
            return Card(margin: const EdgeInsets.only(bottom: 12),
              child: Padding(padding: const EdgeInsets.all(12), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('${r.pickupLocation} → ${r.destinationLocation}',
                      style: const TextStyle(fontWeight: FontWeight.bold))),
                    Chip(label: Text(r.status, style: TextStyle(color: _statusColor(r.status), fontSize: 11)),
                      backgroundColor: _statusColor(r.status).withValues(alpha: 0.1)),
                  ]),
                  Text('${r.passengers} abiria', style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                  Text(DateFormat('dd MMM HH:mm').format(r.pickupAt.toLocal()),
                    style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                  Text(r.priceLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ],
              )),
            );
          },
        );
      },
    ),
  );
}
