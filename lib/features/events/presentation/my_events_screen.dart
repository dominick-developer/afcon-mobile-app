import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/event_models.dart';
import '../data/events_repository.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});
  @override
  State<MyEventsScreen> createState() => _S();
}

class _S extends State<MyEventsScreen> {
  late Future<List<MyEvent>> _future;
  @override
  void initState() { super.initState(); _future = EventsRepository().myEvents(); }

  Color _statusColor(String s) => switch (s) {
    'REGISTERED' => AppColors.primary,
    'ATTENDED' => AppColors.success,
    'CANCELLED' => AppColors.grey400,
    _ => AppColors.grey700,
  };

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(title: const Text('My Events')),
    body: FutureBuilder<List<MyEvent>>(
      future: _future,
      builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.event_busy, size: 80, color: AppColors.grey400),
                  const SizedBox(height: 12),
                  const Text('Hakuna events bado.'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => c.go('/events'),
                    child: const Text('Browse Events'),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final me = items[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => c.go('/events/${me.event.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(me.event.name,
                            style: const TextStyle(fontWeight: FontWeight.bold))),
                          Chip(
                            label: Text(me.status, style: TextStyle(color: _statusColor(me.status), fontSize: 10)),
                            backgroundColor: _statusColor(me.status).withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      if (me.event.location != null)
                        Text(me.event.location!, style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                      Text(DateFormat('EEE dd MMM • HH:mm').format(me.event.startAt.toLocal()),
                        style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
