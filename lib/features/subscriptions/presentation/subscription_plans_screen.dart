import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/storage/preferences.dart';
import '../data/subscription_models.dart';
import '../data/subscription_repository.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final String businessId;
  const SubscriptionPlansScreen({super.key, required this.businessId});
  @override
  State<SubscriptionPlansScreen> createState() => _S();
}

class _S extends State<SubscriptionPlansScreen> {
  late Future<List<SubscriptionPlan>> _future;
  String _iso = 'TZ';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _iso = await AppPreferences.getCountry() ?? 'TZ';
    if (mounted) {
      setState(() => _future = SubscriptionRepository().listPlans(_iso));
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Subscription Plans')),
    body: FutureBuilder<List<SubscriptionPlan>>(
      future: _future,
      builder: (c, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final plans = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Chagua plan inayofaa biashara yako',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...plans.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                        Chip(
                          label: Text(p.priceLabel, style: const TextStyle(color: Colors.white)),
                          backgroundColor: p.priceMinor == 0 ? AppColors.success : AppColors.primary,
                        ),
                      ],
                    ),
                    if (p.features.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...p.features.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          const Icon(Icons.check, size: 14, color: AppColors.success),
                          const SizedBox(width: 6),
                          Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 12)),
                        ]),
                      )),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => c.go('/subscriptions/checkout/${widget.businessId}/${p.id}'),
                        child: Text(p.priceMinor == 0 ? 'Anza Bure' : 'Chagua ${p.name}'),
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        );
      },
    ),
  );
}
