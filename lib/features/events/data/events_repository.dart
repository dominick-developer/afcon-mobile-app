import '../../../core/api/api_client.dart';
import 'event_models.dart';

class EventsRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<EventCategory>> categories() async {
    final r = await _dio.get('/events/categories');
    return (r.data['data'] as List).map((e) => EventCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AppEvent>> list({String? categoryId, String? search}) async {
    final r = await _dio.get('/events', queryParameters: {
      if (categoryId != null) 'categoryId': categoryId,
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List).map((e) => AppEvent.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AppEvent> get(String id) async {
    final r = await _dio.get('/events/$id');
    return AppEvent.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<void> register(String eventId) async {
    await _dio.post('/events/$eventId/register');
  }

  Future<void> unregister(String eventId) async {
    await _dio.delete('/events/$eventId/register');
  }

  Future<List<MyEvent>> myEvents() async {
    final r = await _dio.get('/events/me');
    return (r.data['data'] as List).map((e) => MyEvent.fromJson(e as Map<String, dynamic>)).toList();
  }
}
