import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../football/data/football_models.dart';
import 'fan_preferences_models.dart';

class FanPreferencesRepository {
  final _dio = ApiClient.instance.dio;

  Future<FanPreferences> get() async {
    try {
      final r = await _dio.get('/profiles/fan/me');
      return FanPreferences.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<FanPreferences> update({
    required String language,
    required List<String> teamIds,
    required List<String> interests,
  }) async {
    try {
      final r = await _dio.put('/profiles/fan/me', data: {
        'language': language,
        'teamIds': teamIds,
        'interests': interests,
      });
      return FanPreferences.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Loads all available teams for the picker.
  /// Falls back to empty list if endpoint is not yet available.
  Future<List<FanTeam>> listTeams() async {
    try {
      final r = await _dio.get('/football/teams');
      final data = (r.data is Map<String, dynamic> &&
              r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      return data
          .whereType<Map<String, dynamic>>()
          .map(FanTeam.fromJson)
          .toList();
    } on DioException {
      return <FanTeam>[];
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