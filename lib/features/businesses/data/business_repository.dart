import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'business_models.dart';

class BusinessRepository {
  final _dio = ApiClient.instance.dio;

  /// GET /businesses/me — returns businesses owned by current user
  Future<List<Business>> getMyBusinesses() async {
    try {
      final r = await _dio.get('/businesses/me');
      final data = (r.data is Map<String, dynamic> &&
              r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);

      return data
          .whereType<Map<String, dynamic>>()
          .map(Business.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }
/// POST /businesses/:id/verification
Future<void> submitVerification({
  required String businessId,
  required String documentType,
  required String documentReference,
}) async {
  try {
    await _dio.post('/businesses/$businessId/verification', data: {
      'documentType': documentType,
      'documentReference': documentReference,
    });
  } on DioException catch (e) {
    throw _map(e);
  }
}
  ApiException _map(DioException e) {
    final data = e.response?.data;
    String msg = 'Network error';
    if (data is Map && data['message'] != null) {
      msg = data['message'].toString();
    }
    return ApiException(message: msg, statusCode: e.response?.statusCode);
  }
}