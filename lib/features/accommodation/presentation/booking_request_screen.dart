import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/accommodation_repository.dart';

class BookingRequestScreen extends StatefulWidget {
  final String accommodationId, unitId;
  const BookingRequestScreen({super.key, required this.accommodationId, required this.unitId});
  @override
  State<BookingRequestScreen> createState() => _S();
}

class _S extends State<BookingRequestScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _start = DateTime.now().add(const Duration(days: 1));
  DateTime _end = DateTime.now().add(const Duration(days: 3));
  int _guests = 1;
  bool _loading = false;
  String? _error;

  Future<void> _pickDate(bool isStart) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        if (isStart) {
          _start = d;
          if (_end.isBefore(_start)) _end = _start.add(const Duration(days: 1));
        } else {
          _end = d;
        }
      });
    }
  }

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      await AccommodationRepository().createBooking(
        unitId: widget.unitId,
        startDate: _start.toIso8601String().split('T')[0],
        endDate: _end.toIso8601String().split('T')[0],
        guests: _guests,
        guestName: _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
        guestPhone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking imetumwa. Provider atakagua.')),
        );
        context.go('/bookings/me');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Booking Request')),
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
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppColors.primary),
            title: const Text('Kuingia'),
            subtitle: Text(_start.toIso8601String().split('T')[0]),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _pickDate(true),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppColors.primary),
            title: const Text('Kutoka'),
            subtitle: Text(_end.toIso8601String().split('T')[0]),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => _pickDate(false),
          ),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Wageni: '),
            IconButton(icon: const Icon(Icons.remove_circle_outline),
              onPressed: _guests > 1 ? () => setState(() => _guests--) : null),
            Text('$_guests', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => setState(() => _guests++)),
          ]),
          const SizedBox(height: 16),
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Jina lako (optional)', prefixIcon: Icon(Icons.person))),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Simu (optional)', prefixIcon: Icon(Icons.phone))),
          const SizedBox(height: 12),
          TextField(controller: _notesCtrl, maxLines: 2,
            decoration: const InputDecoration(labelText: 'Maelezo (optional)')),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Tuma Booking Request'),
          ),
        ],
      ),
    ),
  );
}
