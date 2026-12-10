import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/transport_models.dart';
import '../data/transport_repository.dart';

class ProviderTransportScreen extends StatefulWidget {
  final String businessId;
  const ProviderTransportScreen({super.key, required this.businessId});
  @override
  State<ProviderTransportScreen> createState() => _S();
}

class _S extends State<ProviderTransportScreen> {
  late Future<List<TransportRequest>> _future;
  @override
  void initState() { super.initState(); _future = TransportRepository().providerRequests(widget.businessId); }
  void _reload() => setState(() => _future = TransportRepository().providerRequests(widget.businessId));

  Future<void> _update(TransportRequest r, String status) async {
    int? price;
    if (status == 'ACCEPTED') {
      final ctrl = TextEditingController(text: r.quotedPriceMinor != null ? '${r.quotedPriceMinor! ~/ 100}' : '');
      final result = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Bei ya kutoa (TZS)'),
          content: TextField(controller: ctrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Bei (shilingi)')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(c, ctrl.text.trim()), child: const Text('OK')),
          ],
        ),
      );
      if (result == null) return;
      price = (int.tryParse(result) ?? 0) * 100;
    }
    await TransportRepository().providerUpdateStatus(r.id, status, quotedPriceMinor: price);
    _reload();
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Provider Requests')),
    body: FutureBuilder<List<TransportRequest>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Hakuna requests bado.'));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final r = items[i];
            return Card(margin: const EdgeInsets.only(bottom: 12),
              child: Padding(padding: const EdgeInsets.all(12), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${r.pickupLocation} → ${r.destinationLocation}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${r.passengers} abiria • ${DateFormat("dd MMM HH:mm").format(r.pickupAt.toLocal())}',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                  Text('Status: ${r.status}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  Text(r.priceLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, children: ['ACCEPTED', 'IN_PROGRESS', 'COMPLETED', 'REJECTED']
                    .map((s) => OutlinedButton(
                      onPressed: r.status == s ? null : () => _update(r, s),
                      child: Text(s, style: const TextStyle(fontSize: 10)),
                    )).toList()),
                ],
              )),
            );
          },
        );
      },
    ),
  );
}
