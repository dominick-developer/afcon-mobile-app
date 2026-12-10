import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _S();
}

class _S extends State<CartScreen> {
  late Future<Cart> _future;

  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().getCart();
  }

  void _reload() => setState(() => _future = MarketplaceRepository().getCart());

  Future<void> _remove(String id) async {
    await MarketplaceRepository().removeCartItem(id);
    _reload();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Cart')),
    body: FutureBuilder<Cart>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final cart = snap.data!;
        if (cart.items.isEmpty) {
          return const Center(child: Text('Cart yako ni tupu.'));
        }
        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: cart.items.length,
                itemBuilder: (_, i) {
                  final it = cart.items[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text('${it.productName} (${it.variant.name})'),
                      subtitle: Text('${it.quantity} × ${it.variant.priceLabel}\n${it.businessName}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.error),
                        onPressed: () => _remove(it.id),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.grey50,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Jumla:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        '${cart.currency ?? ""} ${(cart.subtotalMinor / 100).toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => c.go('/marketplace/checkout'),
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
