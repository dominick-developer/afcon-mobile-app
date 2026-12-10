import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../tourism/data/tourism_models.dart';
import '../../tourism/data/tourism_repository.dart';

class MyBusinessesScreen extends StatefulWidget {
  const MyBusinessesScreen({super.key});
  @override
  State<MyBusinessesScreen> createState() => _S();
}

class _S extends State<MyBusinessesScreen> {
  late Future<List<Business>> _future;

  @override
  void initState() {
    super.initState();
    _future = TourismRepository().getMyBusinesses();
  }

  Color _statusColor(String s) => switch (s) {
    'VERIFIED' => AppColors.success,
    'PENDING' => AppColors.warning,
    'REJECTED' => AppColors.error,
    'SUSPENDED' => AppColors.grey400,
    _ => AppColors.grey700,
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Biashara Zangu'),
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => c.go('/businesses/register'),
        ),
      ],
    ),
    body: FutureBuilder<List<Business>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Hauna biashara bado.', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => c.go('/businesses/register'),
                    child: const Text('Sajili Biashara ya Kwanza'),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final b = items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(b.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        Chip(
                          label: Text(b.status, style: TextStyle(color: _statusColor(b.status), fontSize: 11)),
                          backgroundColor: _statusColor(b.status).withValues(alpha: 0.1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(b.countryName, style: const TextStyle(color: AppColors.grey700)),
                    if (b.status == 'PENDING') ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'ℹ️  Inasubiri uthibitisho kutoka admin. Baada ya ku-verify, biashara itaonekana kwenye directory.',
                          style: TextStyle(fontSize: 12, color: AppColors.warning),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
