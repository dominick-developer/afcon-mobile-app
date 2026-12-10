import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../data/event_models.dart';
import '../data/events_repository.dart';

class EventsHomeScreen extends StatefulWidget {
  const EventsHomeScreen({super.key});
  @override
  State<EventsHomeScreen> createState() => _S();
}

class _S extends State<EventsHomeScreen> {
  late Future<List<AppEvent>> _future;
  String? _selectedCategoryId;
  List<EventCategory> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
    EventsRepository().categories().then((c) {
      if (mounted) setState(() => _categories = c);
    });
  }

  void _load() => setState(() => _future = EventsRepository().list(categoryId: _selectedCategoryId));

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Events'),
      actions: [
        IconButton(icon: const Icon(Icons.event_available), onPressed: () => c.go('/events/me')),
      ],
    ),
    body: Column(
      children: [
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('Zote'),
                  selected: _selectedCategoryId == null,
                  onSelected: (_) { setState(() { _selectedCategoryId = null; _load(); }); },
                ),
              ),
              ..._categories.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat.name),
                  selected: _selectedCategoryId == cat.id,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategoryId = _selectedCategoryId == cat.id ? null : cat.id;
                      _load();
                    });
                  },
                ),
              )),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<AppEvent>>(
            future: _future,
            builder: (c, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (snap.hasError) return Center(child: Text('Hitilafu: ${snap.error}'));
              final items = snap.data ?? [];
              if (items.isEmpty) return const Center(child: Text('Hakuna events bado.'));
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final e = items[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => c.go('/events/${e.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.categoryName != null)
                              Chip(
                                label: Text(e.categoryName!, style: const TextStyle(fontSize: 10)),
                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                visualDensity: VisualDensity.compact,
                              ),
                            const SizedBox(height: 8),
                            Text(e.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Row(children: [
                              const Icon(Icons.schedule, size: 14, color: AppColors.grey700),
                              const SizedBox(width: 4),
                              Text(DateFormat('EEE dd MMM • HH:mm').format(e.startAt.toLocal()),
                                style: const TextStyle(fontSize: 12, color: AppColors.grey700)),
                            ]),
                            if (e.location != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(children: [
                                  const Icon(Icons.place, size: 14, color: AppColors.grey700),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(e.location!, style: const TextStyle(fontSize: 12, color: AppColors.grey700),
                                    overflow: TextOverflow.ellipsis)),
                                ]),
                              ),
                            const SizedBox(height: 8),
                            Text('${e.registrationCount}${e.capacity != null ? "/${e.capacity}" : ""} wamejisajili',
                              style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}
