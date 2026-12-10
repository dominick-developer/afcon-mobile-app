import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/transport_models.dart';
import '../data/transport_repository.dart';

class TransportProvidersScreen extends StatefulWidget {
  final String? categoryId;
  const TransportProvidersScreen({super.key, this.categoryId});
  @override
  State<TransportProvidersScreen> createState() => _S();
}

class _S extends State<TransportProvidersScreen> {
  late Future<List<TransportProvider>> _future;
  @override
  void initState() {
    super.initState();
    _future = TransportRepository().providers(categoryId: widget.categoryId);
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Transport Providers')),
    body: FutureBuilder<List<TransportProvider>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna providers.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final p = items[i];
            return Card(margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.primary,
                  child: Icon(Icons.directions_car, color: Colors.white)),
                title: Text(p.businessName, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text([
                  if (p.serviceAreas.isNotEmpty) p.serviceAreas.join(', '),
                  if (p.services.isNotEmpty) 'Kuanzia ${p.services[0].priceLabel}',
                ].join(' • ')),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => c.go('/transport/providers/${p.id}'),
              ),
            );
          },
        );
      },
    ),
  );
}
