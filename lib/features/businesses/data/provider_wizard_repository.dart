import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'business_models.dart';
import 'business_wizard_models.dart';
import 'provider_wizard_models.dart';

class ProviderWizardRepository {
  final _dio = ApiClient.instance.dio;

  Future<Business?> findExistingDraft() async {
    try {
      final r = await _dio.get('/businesses/me');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      final list = data
          .whereType<Map<String, dynamic>>()
          .map(Business.fromJson)
          .toList();
      for (final b in list) {
        if (b.verifications.isEmpty) return b;
      }
      return null;
    } on DioException {
      return null;
    }
  }

  /// Step 2 — create or update the provider business.
  Future<Business> saveStep2({
    String? businessId,
    required String name,
    required String countryCode,
    required ProviderType providerType,
    String? description,
    String? registrationNumber,
  }) async {
    try {
      if (businessId == null) {
        final r = await _dio.post('/businesses', data: {
          'name': name,
          'countryCode': countryCode,
          'providerType': providerType.apiValue,
          if (description != null && description.isNotEmpty)
            'description': description,
          if (registrationNumber != null && registrationNumber.isNotEmpty)
            'registrationNumber': registrationNumber,
        });
        final body = r.data as Map<String, dynamic>;
        final dataField = body['data'] ?? body;
        return Business.fromJson(dataField as Map<String, dynamic>);
      }
      final r = await _dio.put('/businesses/$businessId', data: {
        'name': name,
        'providerType': providerType.apiValue,
        if (description != null) 'description': description,
        if (registrationNumber != null)
          'registrationNumber': registrationNumber,
      });
      return _extractBusiness(r.data, businessId);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Step 3 — location + coverage areas.
  Future<void> saveStep3({
    required String businessId,
    required BusinessLocationData location,
    required List<String> coverageAreas,
  }) async {
    try {
      await _dio.put('/businesses/$businessId', data: {
        'location': location.toJson(),
        'coverageAreas': coverageAreas,
      });
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Step 4 — dynamic provider details (JSON).
  Future<void> saveStep4({
    required String businessId,
    required Map<String, dynamic> providerDetails,
    required BusinessContactData contact,
    required List<BusinessHourData> hours,
  }) async {
    try {
      await _dio.put('/businesses/$businessId', data: {
        'providerDetails': providerDetails,
        'contact': contact.toJson(),
        if (hours.isNotEmpty)
          'hours': hours.map((h) => h.toJson()).toList(),
      });
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Step 5 — upload a document.
  Future<Map<String, dynamic>> uploadDocument({
    required String businessId,
    required String documentType,
    required PlatformFile file,
  }) async {
    try {
      final formData = FormData.fromMap({
        'documentType': documentType,
        'file': MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
        ),
      });
      final r = await _dio.post(
        '/businesses/$businessId/documents',
        data: formData,
      );
      final body = r.data as Map<String, dynamic>;
      return body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Step 5 — submit for review.
  Future<void> submitForReview(String businessId) async {
    try {
      await _dio.post('/businesses/$businessId/submit');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Location endpoints (reused from business wizard).
  Future<List<dynamic>> listCountries() async {
    try {
      final r = await _dio.get('/locations/countries');
      return _extractList(r.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<dynamic>> listRegions(String isoCode) async {
    try {
      final r = await _dio.get('/locations/countries/$isoCode/regions');
      return _extractList(r.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<dynamic>> listCities(String regionId) async {
    try {
      final r = await _dio.get('/locations/regions/$regionId/cities');
      return _extractList(r.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is Map<String, dynamic> && raw['data'] is List) {
      return raw['data'] as List;
    }
    if (raw is List) return raw;
    return <dynamic>[];
  }

  Business _extractBusiness(dynamic raw, String expectedId) {
    final body = raw as Map<String, dynamic>;
    final dataField = body['data'] ?? body;
    if (dataField is List) {
      final match = dataField
          .whereType<Map<String, dynamic>>()
          .firstWhere(
            (e) => e['id'] == expectedId,
            orElse: () => dataField.first as Map<String, dynamic>,
          );
      return Business.fromJson(match);
    }
    if (dataField is Map<String, dynamic>) {
      return Business.fromJson(dataField);
    }
    return Business.fromJson(body);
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