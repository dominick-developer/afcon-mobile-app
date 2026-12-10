import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class ManageOrdersScreen extends StatefulWidget {
  final String businessId;
  const ManageOrdersScreen({super.key, required this.businessId});
  @override
  State<ManageOrdersScreen> createState() => _S();
}

class _S extends State<ManageOrdersScreen> {
  late Future<List<Order>> _future;
  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().sellerOrders(widget.businessId);
  }

  void _reload() => setState(() => _future = MarketplaceRepository().sellerOrders(widget.businessId));

  Future<void> _updateStatus(Order o, String newStatus) async {
    await MarketplaceRepository().sellerUpdateOrderStatus(o.id, newStatus);
    _reload();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Seller Orders')),
    body: FutureBuilder<List<Order>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna orders bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final o = items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold))),
                        Text(o.totalLabel, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Text(DateFormat('dd MMM yyyy HH:mm').format(o.createdAt.toLocal()),
                      style: const TextStyle(fontSize: 11, color: AppColors.grey700)),
                    const SizedBox(height: 8),
                    Text('Status: ${o.status}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: ['CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED']
                        .map((s) => OutlinedButton(
                          onPressed: o.status == s ? null : () => _updateStatus(o, s),
                          child: Text(s, style: const TextStyle(fontSize: 10)),
                        ))
                        .toList(),
                    ),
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
