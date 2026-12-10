import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/subscription_models.dart';
import '../data/subscription_repository.dart';

class MySubscriptionScreen extends StatefulWidget {
  final String businessId;
  const MySubscriptionScreen({super.key, required this.businessId});
  @override
  State<MySubscriptionScreen> createState() => _S();
}

class _S extends State<MySubscriptionScreen> {
  late Future<Map<String, dynamic>?> _subFuture;
  late Future<List<Invoice>> _invFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _subFuture = SubscriptionRepository().getMySubscription(widget.businessId);
      _invFuture = SubscriptionRepository().listInvoices(widget.businessId);
    });
  }

  Color _statusColor(String s) => switch (s) {
    'ACTIVE' => AppColors.success,
    'PENDING' => AppColors.warning,
    'EXPIRED' => AppColors.grey700,
    'CANCELLED' => AppColors.error,
    _ => AppColors.grey700,
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('My Subscription'),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh), onPressed: _reload,
        ),
        IconButton(
          icon: const Icon(Icons.upgrade),
          onPressed: () => c.go('/subscriptions/plans/${widget.businessId}'),
        ),
      ],
    ),
    body: FutureBuilder<Map<String, dynamic>?>(
      future: _subFuture,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final data = snap.data;
        final current = data?['current'];
        final freePlan = data?['freePlan'];

        if (current == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.workspace_premium, size: 80, color: AppColors.grey400),
                  const SizedBox(height: 16),
                  const Text('Hauna subscription bado.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (freePlan != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('Plan ya bure: ${freePlan['name']}',
                        style: const TextStyle(color: AppColors.grey700)),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => c.go('/subscriptions/plans/${widget.businessId}'),
                    child: const Text('Chagua Plan'),
                  ),
                ],
              ),
            ),
          );
        }

        final sub = BusinessSubscription.fromJson(current as Map<String, dynamic>);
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
                        Expanded(
                          child: Text(sub.planName,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                        Chip(
                          label: Text(sub.status, style: TextStyle(color: _statusColor(sub.status), fontSize: 11)),
                          backgroundColor: _statusColor(sub.status).withValues(alpha: 0.1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (sub.startAt != null)
                      Text('Ilianza: ${DateFormat("dd MMM yyyy").format(sub.startAt!)}',
                        style: const TextStyle(color: AppColors.grey700, fontSize: 12)),
                    if (sub.endAt != null)
                      Text('Itaisha: ${DateFormat("dd MMM yyyy").format(sub.endAt!)}',
                        style: const TextStyle(color: AppColors.grey700, fontSize: 12)),
                    if (sub.status == 'ACTIVE' && sub.endAt != null) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _progress(sub),
                        backgroundColor: AppColors.grey100,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Invoices', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FutureBuilder<List<Invoice>>(
              future: _invFuture,
              builder: (c, snap) {
                if (!snap.hasData) return const SizedBox.shrink();
                final invoices = snap.data!;
                if (invoices.isEmpty) return const Text('Hakuna invoices.');
                return Column(
                  children: invoices.map((i) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        i.status == 'PAID' ? Icons.check_circle : Icons.pending,
                        color: i.status == 'PAID' ? AppColors.success : AppColors.warning,
                      ),
                      title: Text('${i.planName} — ${i.amountLabel}'),
                      subtitle: Text(DateFormat('dd MMM yyyy HH:mm').format(i.createdAt.toLocal())),
                      trailing: Chip(
                        label: Text(i.status, style: const TextStyle(fontSize: 10)),
                      ),
                    ),
                  )).toList(),
                );
              },
            ),
          ],
        );
      },
    ),
  );
}

double _progress(BusinessSubscription s) {
  if (s.startAt == null || s.endAt == null) return 0;
  final total = s.endAt!.difference(s.startAt!).inSeconds;
  final elapsed = DateTime.now().difference(s.startAt!).inSeconds;
  if (total <= 0) return 0;
  return (elapsed / total).clamp(0.0, 1.0);
}
