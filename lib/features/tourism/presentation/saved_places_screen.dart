import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/tourism_models.dart';
import '../data/tourism_repository.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});
  @override
  State<SavedPlacesScreen> createState() => _S();
}

class _S extends State<SavedPlacesScreen> {
  late Future<List<Destination>> _future;
  @override
  void initState() {
    super.initState();
    _future = TourismRepository().getFavorites();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Saved Places')),
    body: FutureBuilder<List<Destination>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Huna places zilizohifadhiwa. Bonyeza ♡ kwenye destination kuongeza.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey700)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.favorite, color: AppColors.error),
              title: Text(items[i].name),
              subtitle: Text(items[i].countryName),
              onTap: () => c.go('/explore/destinations/${items[i].id}'),
            ),
          ),
        );
      },
    ),
  );
}
