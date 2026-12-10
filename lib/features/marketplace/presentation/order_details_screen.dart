import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});
  @override
  State<OrderDetailsScreen> createState() => _S();
}

class _S extends State<OrderDetailsScreen> {
  late Future<Order> _future;
  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().getOrder(widget.orderId);
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Order')),
    body: FutureBuilder<Order>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final o = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle, color: AppColors.success),
                        const SizedBox(width: 8),
                        const Text('Order imewekwa!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Namba: ${o.orderNumber}', style: const TextStyle(color: AppColors.grey700)),
                    Text('Tarehe: ${DateFormat('dd MMM yyyy HH:mm').format(o.createdAt.toLocal())}', style: const TextStyle(color: AppColors.grey700)),
                    Text('Hali: ${o.status}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Bidhaa', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...o.items.map((it) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(it.productName),
                subtitle: Text('${it.quantity} × ${it.variant.priceLabel}'),
                trailing: Text(
                  '${it.variant.currency} ${(it.lineTotalMinor / 100).toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('JUMLA', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(o.totalLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
              ],
            ),
          ],
        );
      },
    ),
  );
}
