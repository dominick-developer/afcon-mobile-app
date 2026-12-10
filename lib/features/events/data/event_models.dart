class EventCategory {
  final String id, name;
  EventCategory({required this.id, required this.name});
  factory EventCategory.fromJson(Map<String, dynamic> j) =>
    EventCategory(id: j['id'], name: j['name']);
}

class AppEvent {
  final String id, name;
  final String? description, location, coverUrl, categoryName;
  final DateTime startAt, endAt;
  final int registrationCount;
  final int? capacity;

  AppEvent({
    required this.id, required this.name, this.description, this.location,
    this.coverUrl, this.categoryName,
    required this.startAt, required this.endAt,
    required this.registrationCount, this.capacity,
  });

  factory AppEvent.fromJson(Map<String, dynamic> j) => AppEvent(
    id: j['id'], name: j['name'], description: j['description'],
    location: j['location'], coverUrl: j['coverUrl'],
    categoryName: j['category']?['name'],
    startAt: DateTime.parse(j['startAt']),
    endAt: DateTime.parse(j['endAt']),
    registrationCount: j['_count']?['registrations'] ?? 0,
    capacity: j['capacity'],
  );

  bool get isFull => capacity != null && registrationCount >= capacity!;
}

class MyEvent {
  final String id, status;
  final DateTime registeredAt;
  final AppEvent event;
  MyEvent({required this.id, required this.status, required this.registeredAt, required this.event});
  factory MyEvent.fromJson(Map<String, dynamic> j) => MyEvent(
    id: j['id'], status: j['status'],
    registeredAt: DateTime.parse(j['registeredAt']),
    event: AppEvent.fromJson(j['event'] as Map<String, dynamic>),
  );
}
