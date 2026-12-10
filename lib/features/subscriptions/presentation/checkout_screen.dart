import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/subscription_models.dart';
import '../data/subscription_repository.dart';

class SubscriptionCheckoutScreen extends StatefulWidget {
  final String businessId, planId;
  const SubscriptionCheckoutScreen({
    super.key, required this.businessId, required this.planId,
  });
  @override
  State<SubscriptionCheckoutScreen> createState() => _S();
}

class _S extends State<SubscriptionCheckoutScreen> {
  bool _loading = false;
  bool _paying = false;
  String? _error;
  CheckoutResult? _result;

  Future<void> _checkout() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await SubscriptionRepository().checkout(
        businessId: widget.businessId, planId: widget.planId,
      );
      setState(() => _result = r);
      if (r.activated) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plan activated successfully!')),
          );
          context.go('/subscriptions/me/${widget.businessId}');
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pay() async {
    if (_result?.paymentId == null) return;
    setState(() => _paying = true);
    try {
      // Dev only: simulate provider success
      await SubscriptionRepository().simulateMockPayment(_result!.paymentId!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment successful! Plan activated.')),
        );
        context.go('/subscriptions/me/${widget.businessId}');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!, style: const TextStyle(color: AppColors.error)),
            ),
          if (_result == null) ...[
            const Icon(Icons.receipt_long, size: 80, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Bonyeza "Endelea" ili kuanza checkout. Utalipia kwa njia salama.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _checkout,
              child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Endelea'),
            ),
          ] else if (_result!.requiresPayment) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Malipo yanayosubiri',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Kiasi: ${_result!.currency} ${(int.parse(_result!.amountMinor!) / 100).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    Text('Reference: ${_result!.providerReference}',
                      style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '🧪 DEV: Hii ni mock payment. Bonyeza "Simulate Payment" kufanikisha. Kwenye production, utaelekezwa kwenye M-Pesa/Tigo/MTN.',
                        style: TextStyle(fontSize: 12, color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _paying ? null : _pay,
              child: _paying
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Simulate Payment (Dev)'),
            ),
          ],
        ],
      ),
    ),
  );
}
