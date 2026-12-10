import '../../../core/api/api_client.dart';
import 'transport_models.dart';

class TransportRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<TransportCategory>> categories() async {
    final r = await _dio.get('/transport/categories');
    return (r.data['data'] as List).map((e) => TransportCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<TransportProvider>> providers({String? categoryId, String? search}) async {
    final r = await _dio.get('/transport/providers', queryParameters: {
      if (categoryId != null) 'categoryId': categoryId,
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List).map((e) => TransportProvider.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TransportProvider> getProvider(String id) async {
    final r = await _dio.get('/transport/providers/$id');
    return TransportProvider.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<TransportRequest> createRequest({
    required String providerId, required String pickupLocation,
    required String destinationLocation, required String pickupAt,
    required int passengers, String? notes,
  }) async {
    final r = await _dio.post('/transport/requests', data: {
      'providerId': providerId, 'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation, 'pickupAt': pickupAt,
      'passengers': passengers, if (notes != null) 'notes': notes,
    });
    return TransportRequest.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<TransportRequest>> myRequests() async {
    final r = await _dio.get('/transport/requests/me');
    return (r.data['data'] as List).map((e) => TransportRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> cancelRequest(String id) => _dio.patch('/transport/requests/$id/cancel');

  Future<List<TransportRequest>> providerRequests(String businessId) async {
    final r = await _dio.get('/provider/transport/requests/$businessId');
    return (r.data['data'] as List).map((e) => TransportRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> providerUpdateStatus(String requestId, String status, {int? quotedPriceMinor}) async {
    await _dio.patch('/provider/transport/requests/$requestId/status', data: {
      'status': status,
      if (quotedPriceMinor != null) 'quotedPriceMinor': quotedPriceMinor.toString(),
    });
  }
}
