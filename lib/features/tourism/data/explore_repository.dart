import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'explore_models.dart';

class ExploreRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<ExploreCategory>> getCategories(String countryIsoCode) async {
    try {
      final r = await _dio.get('/explore/$countryIsoCode/categories');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is Map)
          ? r.data['data'] as Map<String, dynamic>
          : (r.data is Map<String, dynamic> ? r.data as Map<String, dynamic> : <String, dynamic>{});
      final list = (data['categories'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ExploreCategory.fromJson)
          .toList();
      return list;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<ExploreDestinationsResult> getDestinations({
    required String countryIsoCode,
    List<String> type = const [],
    List<String> region = const [],
    List<String> experience = const [],
    bool? familyFriendly,
    bool? verifiedOnly,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final r = await _dio.get(
        '/explore/$countryIsoCode/destinations',
        queryParameters: {
          if (type.isNotEmpty) 'type': type,
          if (region.isNotEmpty) 'region': region,
          if (experience.isNotEmpty) 'experience': experience,
          if (familyFriendly == true) 'family_friendly': 'true',
          if (verifiedOnly == true) 'verified_only': 'true',
          if (search != null && search.isNotEmpty) 'search': search,
          'page': page,
          'limit': limit,
        },
      );
      return ExploreDestinationsResult.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<ExploreFilterDefinition>> getDestinationFilters(
      String countryIsoCode) async {
    try {
      final r = await _dio.get('/explore/$countryIsoCode/destinations/filters');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is Map)
          ? r.data['data'] as Map<String, dynamic>
          : (r.data is Map<String, dynamic> ? r.data as Map<String, dynamic> : <String, dynamic>{});
      return (data['filters'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ExploreFilterDefinition.fromJson)
          .toList();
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