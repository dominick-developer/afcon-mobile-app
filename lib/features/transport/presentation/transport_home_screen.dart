import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/transport_models.dart';
import '../data/transport_repository.dart';

class TransportHomeScreen extends StatefulWidget {
  const TransportHomeScreen({super.key});
  @override
  State<TransportHomeScreen> createState() => _S();
}

class _S extends State<TransportHomeScreen> {
  late Future<List<TransportCategory>> _future;
  @override
  void initState() { super.initState(); _future = TransportRepository().categories(); }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Transport'),
      actions: [IconButton(icon: const Icon(Icons.receipt_long), onPressed: () => c.go('/transport/requests/me'))],
    ),
    body: FutureBuilder<List<TransportCategory>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.directions_car),
              label: const Text('Browse All Providers'),
              onPressed: () => c.go('/transport/providers'),
            ),
            const SizedBox(height: 24),
            const Text('Categories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...items.map((cat) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.category, color: AppColors.primary),
                title: Text(cat.name),
                onTap: () => c.go('/transport/providers?categoryId=${cat.id}'),
              ),
            )),
          ],
        );
      },
    ),
  );
}
