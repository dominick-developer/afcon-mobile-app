import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});
  @override
  State<MyOrdersScreen> createState() => _S();
}

class _S extends State<MyOrdersScreen> {
  late Future<List<Order>> _future;
  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().myOrders();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Orders')),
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
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${o.items.length} items • ${DateFormat('dd MMM yyyy HH:mm').format(o.createdAt.toLocal())}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(o.totalLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(o.status, style: const TextStyle(fontSize: 11, color: AppColors.primary)),
                  ],
                ),
                onTap: () => c.go('/marketplace/orders/${o.id}'),
              ),
            );
          },
        );
      },
    ),
  );
}
