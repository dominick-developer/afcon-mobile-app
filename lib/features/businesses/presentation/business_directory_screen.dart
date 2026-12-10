import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../tourism/data/tourism_models.dart';
import '../../tourism/data/tourism_repository.dart';

class BusinessDirectoryScreen extends StatefulWidget {
  const BusinessDirectoryScreen({super.key});
  @override
  State<BusinessDirectoryScreen> createState() => _S();
}

class _S extends State<BusinessDirectoryScreen> {
  late Future<List<Business>> _future;

  @override
  void initState() {
    super.initState();
    _future = TourismRepository().listBusinesses();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Business Directory'),
      actions: [
        IconButton(
          icon: const Icon(Icons.add_business),
          onPressed: () => c.go('/businesses/register'),
        ),
        IconButton(
          icon: const Icon(Icons.dashboard),
          onPressed: () => c.go('/businesses/mine'),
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
                  const Text('Hakuna biashara zilizothibitishwa bado.', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => c.go('/businesses/register'),
                    child: const Text('Sajili Biashara'),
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
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.1),
                  child: const Icon(Icons.storefront, color: AppColors.secondary),
                ),
                title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(b.countryName),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => c.go('/businesses/${b.id}'),
              ),
            );
          },
        );
      },
    ),
  );
}
