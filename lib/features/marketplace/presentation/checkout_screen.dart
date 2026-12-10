import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _S();
}

class _S extends State<CheckoutScreen> {
  final _addrCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  late Future<Cart> _future;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().getCart();
  }

  Future<void> _placeOrder(Cart cart) async {
    setState(() => _placing = true);
    try {
      final items = cart.items
          .map((it) => {'variantId': it.variantId, 'quantity': it.quantity})
          .toList();
      final order = await MarketplaceRepository().createOrder(
        items,
        deliveryAddress: _addrCtrl.text.trim().isEmpty ? null : _addrCtrl.text.trim(),
      );
      if (mounted) context.go('/marketplace/orders/${order.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: FutureBuilder<Cart>(
      future: _future,
      builder: (c, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final cart = snap.data!;
        if (cart.items.isEmpty) {
          return const Center(child: Text('Cart tupu.'));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Anwani ya delivery',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _addrCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Mfano: Mikocheni, Dar es Salaam',
              ),
            ),
            const SizedBox(height: 16),
            const Text('Maelezo (optional)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                hintText: 'Mfano: Nipigie simu kabla',
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ...cart.items.map((it) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('${it.productName} × ${it.quantity}')),
                          Text(it.variant.priceLabel),
                        ],
                      ),
                    )),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Jumla',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(cart.totalLabel,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _placing ? null : () => _placeOrder(cart),
              child: _placing
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Weka Order (Cash on Delivery)'),
            ),
          ],
        );
      },
    ),
  );
}
