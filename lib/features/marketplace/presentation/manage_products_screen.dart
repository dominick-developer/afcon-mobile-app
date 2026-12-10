import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../data/marketplace_models.dart';
import '../data/marketplace_repository.dart';

class ManageProductsScreen extends StatefulWidget {
  final String businessId;
  const ManageProductsScreen({super.key, required this.businessId});
  @override
  State<ManageProductsScreen> createState() => _S();
}

class _S extends State<ManageProductsScreen> {
  late Future<List<Product>> _future;
  @override
  void initState() {
    super.initState();
    _future = MarketplaceRepository().sellerProducts(widget.businessId);
  }

  void _reload() => setState(() => _future = MarketplaceRepository().sellerProducts(widget.businessId));

  Future<void> _editStock(ProductVariant v) async {
    final ctrl = TextEditingController(text: v.inStock.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Stock: ${v.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Idadi mpya'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, int.tryParse(ctrl.text)), child: const Text('Save')),
        ],
      ),
    );
    if (result != null && result >= 0) {
      await MarketplaceRepository().sellerUpdateInventory(v.id, result);
      _reload();
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Products')),
    body: FutureBuilder<List<Product>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna products.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final p = items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...p.variants.map((v) => Row(
                      children: [
                        Expanded(child: Text('${v.name} — ${v.priceLabel}')),
                        Text('Stock: ${v.inStock}'),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18, color: AppColors.primary),
                          onPressed: () => _editStock(v),
                        ),
                      ],
                    )),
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
