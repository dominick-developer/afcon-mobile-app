import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_storage.dart';
import 'auth_models.dart';

class AuthRepository {
  final _dio = ApiClient.instance.dio;

  Future<AuthResponse> register({
    String? email,
    String? phone,
    required String password,
    required String fullName,
    required String countryCode,
    String accountType = 'FAN',
  }) async {
    try {
      final r = await _dio.post('/auth/register', data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'password': password,
        'fullName': fullName,
        'countryCode': countryCode,
        'accountType': accountType,
      });
      final a = AuthResponse.fromJson(r.data as Map<String, dynamic>);
      await SecureStorage.saveTokens(
        access: a.accessToken,
        refresh: a.refreshToken,
      );
      return a;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _dio.post('/auth/reset-password', data: {
        'email': email,
        'code': code,
        'password': newPassword,
      });
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<AuthResponse> login({
    String? email,
    String? phone,
    required String password,
  }) async {
    try {
      final r = await _dio.post('/auth/login', data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'password': password,
      });
      final a = AuthResponse.fromJson(r.data as Map<String, dynamic>);
      await SecureStorage.saveTokens(
        access: a.accessToken,
        refresh: a.refreshToken,
      );
      return a;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException {
      // Ignore backend errors — still clear local tokens
    } finally {
      await SecureStorage.clearTokens();
    }
  }

  Future<bool> isLoggedIn() async {
    final t = await SecureStorage.accessToken;
    return t != null && t.isNotEmpty;
  }

  /// GET /auth/me — full current user with profile + destination
  Future<CurrentUser> me() async {
    try {
      final r = await _dio.get('/auth/me');
      final data = (r.data is Map<String, dynamic> &&
              r.data['data'] is Map<String, dynamic>)
          ? r.data['data'] as Map<String, dynamic>
          : (r.data is Map<String, dynamic>
              ? r.data as Map<String, dynamic>
              : <String, dynamic>{});
      return CurrentUser.fromJson(data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> verifyEmail(String code) async {
    try {
      await _dio.post('/auth/verify-email', data: {'code': code});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> verifyPhone(String code) async {
    try {
      await _dio.post('/auth/verify-phone', data: {'code': code});
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> resendOtp({required String channel}) async {
    try {
      await _dio.post('/auth/resend-otp', data: {'channel': channel});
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

class CurrentUser {
  final String id;
  final String? email;
  final String? phone;
  final String? emailVerifiedAt;
  final String? phoneVerifiedAt;
  final String status;
  final String fullName;
  final String? avatarUrl;
  final String? countryId;
  final String language;
  final List<String> roles;
  final String accountType;
  final String dashboardDestination;

  bool get isEmailVerified => emailVerifiedAt != null;
  bool get isPhoneVerified => phoneVerifiedAt != null;

  CurrentUser({
    required this.id,
    this.email,
    this.phone,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    required this.status,
    required this.fullName,
    this.avatarUrl,
    this.countryId,
    required this.language,
    required this.roles,
    required this.accountType,
    required this.dashboardDestination,
  });

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? 'Fan' : parts.first;
  }

  factory CurrentUser.fromJson(Map<String, dynamic> j) {
    final profile = (j['profile'] as Map<String, dynamic>?) ?? {};
    return CurrentUser(
      id: j['id']?.toString() ?? '',
      email: j['email'] as String?,
      phone: j['phone'] as String?,
      emailVerifiedAt: j['emailVerifiedAt'] as String?,
      phoneVerifiedAt: j['phoneVerifiedAt'] as String?,
      status: j['status'] as String? ?? 'ACTIVE',
      fullName: profile['fullName'] as String? ?? 'Fan',
      avatarUrl: profile['avatarUrl'] as String?,
      countryId: profile['countryId'] as String?,
      language: profile['language'] as String? ?? 'en',
      roles: (j['roles'] as List? ?? []).map((e) => e.toString()).toList(),
      accountType: j['accountType'] as String? ?? 'fan',
      dashboardDestination:
          j['dashboardDestination'] as String? ?? '/home',
    );
  }
}
