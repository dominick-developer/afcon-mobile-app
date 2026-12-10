import '../../../core/api/api_client.dart';
import 'accommodation_models.dart';

class AccommodationRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Accommodation>> list({String? search}) async {
    final r = await _dio.get('/accommodations', queryParameters: {
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List).map((e) => Accommodation.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Accommodation> get(String id) async {
    final r = await _dio.get('/accommodations/$id');
    return Accommodation.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> checkAvailability(String unitId, String from, String to) async {
    final r = await _dio.get('/accommodations/$unitId/availability', queryParameters: {
      'unitId': unitId, 'from': from, 'to': to,
    });
    return (r.data['data'] as Map).cast<String, dynamic>();
  }

  Future<Booking> createBooking({
    required String unitId, required String startDate, required String endDate,
    required int guests, String? guestName, String? guestPhone, String? notes,
  }) async {
    final r = await _dio.post('/bookings', data: {
      'unitId': unitId, 'startDate': startDate, 'endDate': endDate, 'guests': guests,
      if (guestName != null) 'guestName': guestName,
      if (guestPhone != null) 'guestPhone': guestPhone,
      if (notes != null) 'notes': notes,
    });
    return Booking.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Booking>> myBookings() async {
    final r = await _dio.get('/bookings/me');
    return (r.data['data'] as List).map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Booking> getBooking(String id) async {
    final r = await _dio.get('/bookings/$id');
    return Booking.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<void> cancelBooking(String id) => _dio.patch('/bookings/$id/cancel');

  Future<List<Booking>> providerBookings(String businessId) async {
    final r = await _dio.get('/provider/bookings/$businessId');
    return (r.data['data'] as List).map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> providerUpdateStatus(String bookingId, String status) async {
    await _dio.patch('/provider/bookings/$bookingId/status', data: { 'status': status });
  }
}
