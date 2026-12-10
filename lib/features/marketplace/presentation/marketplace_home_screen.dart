import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class MarketplaceHomeScreen extends StatefulWidget {
  const MarketplaceHomeScreen({super.key});
  @override
  State<MarketplaceHomeScreen> createState() => _S();
}

class _S extends State<MarketplaceHomeScreen> {
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().listProducts();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Marketplace'),
      actions: [
        IconButton(icon: const Icon(Icons.receipt_long), onPressed: () => c.go('/marketplace/orders')),
        IconButton(icon: const Icon(Icons.shopping_cart), onPressed: () => c.go('/marketplace/cart')),
        IconButton(icon: const Icon(Icons.store), onPressed: () => c.go('/marketplace/seller')),
      ],
    ),
    body: FutureBuilder<List<Product>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna bidhaa bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final p = items[i];
            final variant = p.variants.isNotEmpty ? p.variants.first : null;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.shopping_bag, color: AppColors.primary),
                ),
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${p.businessName ?? ""}${variant != null ? " • ${variant.priceLabel}" : ""}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => c.go('/marketplace/products/${p.id}'),
              ),
            );
          },
        );
      },
    ),
  );
}
