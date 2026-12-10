import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/transport_repository.dart';

class TransportRequestScreen extends StatefulWidget {
  final String providerId;
  const TransportRequestScreen({super.key, required this.providerId});
  @override
  State<TransportRequestScreen> createState() => _S();
}

class _S extends State<TransportRequestScreen> {
  final _pickupCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _pickupAt = DateTime.now().add(const Duration(hours: 2));
  int _passengers = 1;
  bool _loading = false;
  String? _error;

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context, initialDate: _pickupAt,
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (d == null) return;
    if (!mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_pickupAt));
    if (t == null) return;
    setState(() => _pickupAt = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      await TransportRepository().createRequest(
        providerId: widget.providerId,
        pickupLocation: _pickupCtrl.text.trim(),
        destinationLocation: _destCtrl.text.trim(),
        pickupAt: _pickupAt.toUtc().toIso8601String(),
        passengers: _passengers,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request imetumwa. Provider atakujibu.')),
        );
        context.go('/transport/requests/me');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Transport Request')),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          if (_error != null) Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(_error!, style: const TextStyle(color: AppColors.error)),
          ),
          TextField(controller: _pickupCtrl, decoration: const InputDecoration(
            labelText: 'Mahali pa kuanzia', prefixIcon: Icon(Icons.place))),
          const SizedBox(height: 12),
          TextField(controller: _destCtrl, decoration: const InputDecoration(
            labelText: 'Mahali pa kwenda', prefixIcon: Icon(Icons.flag))),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.schedule, color: AppColors.primary),
            title: const Text('Muda wa kuanza'),
            subtitle: Text('${_pickupAt.toLocal()}'.split('.').first),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: _pickDateTime,
          ),
          Row(children: [
            const Text('Abiria: '),
            IconButton(icon: const Icon(Icons.remove_circle_outline),
              onPressed: _passengers > 1 ? () => setState(() => _passengers--) : null),
            Text('$_passengers', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _passengers++)),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _notesCtrl, maxLines: 2,
            decoration: const InputDecoration(labelText: 'Maelezo (optional)')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Tuma Request'),
          ),
        ],
      ),
    ),
  );
}
