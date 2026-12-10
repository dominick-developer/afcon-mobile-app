import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/event_models.dart';
import '../data/events_repository.dart';

class EventDetailsScreen extends StatefulWidget {
  final String eventId;
  const EventDetailsScreen({super.key, required this.eventId});
  @override
  State<EventDetailsScreen> createState() => _S();
}

class _S extends State<EventDetailsScreen> {
  late Future<AppEvent> _future;
  bool _registering = false;
  bool _registered = false;

  @override
  void initState() { super.initState(); _load(); }

  void _load() {
    _future = EventsRepository().get(widget.eventId);
    EventsRepository().myEvents().then((my) {
      if (mounted) {
        setState(() => _registered = my.any((m) => m.event.id == widget.eventId && m.status == 'REGISTERED'));
      }
    });
  }

  Future<void> _register() async {
    setState(() => _registering = true);
    try {
      if (_registered) {
        await EventsRepository().unregister(widget.eventId);
      } else {
        await EventsRepository().register(widget.eventId);
      }
      setState(() => _registered = !_registered);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_registered ? 'Registration confirmed!' : 'Registration cancelled')),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hitilafu: $e')),
      );
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('Event Details')),
    body: FutureBuilder<AppEvent>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final e = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.event, size: 80, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            if (e.categoryName != null)
              Chip(label: Text(e.categoryName!), backgroundColor: AppColors.primary.withValues(alpha: 0.1)),
            Text(e.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.grey700),
              const SizedBox(width: 6),
              Text(DateFormat('EEE dd MMM yyyy • HH:mm').format(e.startAt.toLocal()),
                style: const TextStyle(color: AppColors.grey700)),
            ]),
            if (e.location != null) Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(children: [
                const Icon(Icons.place, size: 16, color: AppColors.grey700),
                const SizedBox(width: 6),
                Expanded(child: Text(e.location!, style: const TextStyle(color: AppColors.grey700))),
              ]),
            ),
            const SizedBox(height: 16),
            if (e.description != null) Text(e.description!, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Wamejisajili', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('${e.registrationCount}${e.capacity != null ? " / ${e.capacity}" : ""}',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ]),
                    if (e.capacity != null) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: e.registrationCount / e.capacity!,
                        backgroundColor: AppColors.grey100,
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_registering || e.isFull && !_registered) ? null : _register,
              style: ElevatedButton.styleFrom(
                backgroundColor: _registered ? AppColors.error : AppColors.primary,
              ),
              child: _registering
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_registered ? 'Cancel Registration' : (e.isFull ? 'Event is Full' : 'Register Now')),
            ),
          ],
        );
      },
    ),
  );
}
