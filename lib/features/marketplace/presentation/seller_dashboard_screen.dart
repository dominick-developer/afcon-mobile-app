import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_repository.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});
  @override
  State<SellerDashboardScreen> createState() => _S();
}

class _S extends State<SellerDashboardScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().myBusinesses();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Seller Dashboard')),
    body: FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final businesses = snap.data ?? [];
        if (businesses.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Hauna biashara. Sajili kwanza kwenye Business Directory.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey700)),
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: businesses.map((b) {
            final id = b['id'] as String;
            final name = b['name'] as String;
            final status = b['status'] as String;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                        Chip(label: Text(status, style: const TextStyle(fontSize: 11))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: OutlinedButton.icon(
                          icon: const Icon(Icons.inventory_2, size: 18),
                          label: const Text('Products'),
                          onPressed: () => c.go('/marketplace/seller/products/$id'),
                        )),
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton.icon(
                          icon: const Icon(Icons.shopping_bag, size: 18),
                          label: const Text('Orders'),
                          onPressed: () => c.go('/marketplace/seller/orders/$id'),
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    ),
  );
}
