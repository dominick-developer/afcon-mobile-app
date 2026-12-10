import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});
  @override
  State<ProductDetailsScreen> createState() => _S();
}

class _S extends State<ProductDetailsScreen> {
  late Future<Product> _future;
  ProductVariant? _selected;
  int _qty = 1;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().getProduct(widget.productId);
  }

  Future<void> _addToCart() async {
    if (_selected == null) return;
    setState(() => _adding = true);
    try {
      await MarketplaceRepository().addToCart(_selected!.id, _qty);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Imeongezwa kwenye cart')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hitilafu: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Product'),
      actions: [
        IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () => c.go('/marketplace/cart')),
      ],
    ),
    body: FutureBuilder<Product>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final p = snap.data!;
        _selected ??= p.variants.isNotEmpty ? p.variants.first : null;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.shopping_bag, size: 80, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(p.businessName ?? '', style: const TextStyle(color: AppColors.grey700)),
            if (p.description != null) ...[
              const SizedBox(height: 12),
              Text(p.description!),
            ],
            const SizedBox(height: 24),
            const Text('Chagua aina', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...p.variants.map((v) => RadioListTile<ProductVariant>(
              value: v,
              groupValue: _selected,
              onChanged: (val) => setState(() => _selected = val),
              title: Text('${v.name} — ${v.priceLabel}'),
              subtitle: Text('Stock: ${v.inStock}'),
              activeColor: AppColors.primary,
            )),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Idadi: '),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                ),
                Text('$_qty', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => setState(() => _qty++),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_selected == null || _adding) ? null : _addToCart,
              child: _adding
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Ongeza kwenye Cart'),
            ),
          ],
        );
      },
    ),
  );
}
