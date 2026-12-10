import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_storage.dart';
import 'auth_models.dart';

class AuthRepository {
  final _dio = ApiClient.instance.dio;

  Future<AuthResponse> register({
    String? email, String? phone, required String password,
    required String fullName, required String countryCode,
  }) async {
    try {
      final r = await _dio.post('/auth/register', data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'password': password, 'fullName': fullName, 'countryCode': countryCode,
      });
      final a = AuthResponse.fromJson(r.data as Map<String, dynamic>);
      await SecureStorage.saveTokens(access: a.accessToken, refresh: a.refreshToken);
      return a;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<AuthResponse> login({
    String? email, String? phone, required String password,
  }) async {
    try {
      final r = await _dio.post('/auth/login', data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'password': password,
      });
      final a = AuthResponse.fromJson(r.data as Map<String, dynamic>);
      await SecureStorage.saveTokens(access: a.accessToken, refresh: a.refreshToken);
      return a;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> logout() => SecureStorage.clearTokens();

  Future<bool> isLoggedIn() async {
    final t = await SecureStorage.accessToken;
    return t != null && t.isNotEmpty;
  }

  ApiException _map(DioException e) {
    final data = e.response?.data;
    String msg = 'Network error';
    if (data is Map && data['message'] != null) msg = data['message'].toString();
    return ApiException(message: msg, statusCode: e.response?.statusCode);
  }
}
