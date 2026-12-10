import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/accommodation_models.dart';
import '../data/accommodation_repository.dart';

class AccommodationListScreen extends StatefulWidget {
  const AccommodationListScreen({super.key});
  @override
  State<AccommodationListScreen> createState() => _S();
}

class _S extends State<AccommodationListScreen> {
  late Future<List<Accommodation>> _future;
  @override
  void initState() { super.initState(); _future = AccommodationRepository().list(); }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Accommodation'),
      actions: [IconButton(icon: const Icon(Icons.receipt_long), onPressed: () => c.go('/bookings/me'))],
    ),
    body: FutureBuilder<List<Accommodation>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna accommodation bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final a = items[i];
            return Card(margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.grey100,
                  child: Icon(Icons.hotel, color: AppColors.primary),
                ),
                title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${a.businessName}\n${a.startingLabel}', style: const TextStyle(height: 1.4)),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => c.go('/accommodations/${a.id}'),
              ),
            );
          },
        );
      },
    ),
  );
}
