import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'business_models.dart';
import 'business_wizard_models.dart';

class BusinessWizardRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<BusinessCategoryOption>> listCategories() async {
    try {
      final r = await _dio.get('/businesses/categories');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      return data
          .whereType<Map<String, dynamic>>()
          .map(BusinessCategoryOption.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Step 1: check if a draft business already exists (resume flow).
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

  /// Step 2 save (creates business on first save, updates after).
  Future<Business> saveStep2({
    String? businessId,
    required String name,
    required String countryCode,
    String? registrationNumber,
    String? description,
    String? logoUrl,
    List<String>? categoryIds,
    int? yearEstablished,
  }) async {
    try {
      if (businessId == null) {
        // First save → create
        final r = await _dio.post('/businesses', data: {
          'name': name,
          'countryCode': countryCode,
          if (registrationNumber != null && registrationNumber.isNotEmpty)
            'registrationNumber': registrationNumber,
          if (description != null && description.isNotEmpty)
            'description': description,
        });
        final raw = (r.data is Map<String, dynamic> && r.data['data'] is Map)
            ? r.data['data'] as Map<String, dynamic>
            : r.data as Map<String, dynamic>;
        return Business.fromJson(raw);
      }

      // Update existing
      final r = await _dio.put('/businesses/$businessId', data: {
        'name': name,
        if (registrationNumber != null)
          'registrationNumber': registrationNumber,
        if (description != null) 'description': description,
        if (logoUrl != null) 'logoUrl': logoUrl,
        if (categoryIds != null) 'categoryIds': categoryIds,
        if (yearEstablished != null) 'yearEstablished': yearEstablished,
      });
      final body = r.data as Map<String, dynamic>;
      final dataField = body['data'] ?? body;
      if (dataField is List) {
        final match = dataField
            .whereType<Map<String, dynamic>>()
            .firstWhere(
              (e) => e['id'] == businessId,
              orElse: () => dataField.first as Map<String, dynamic>,
            );
        return Business.fromJson(match);
      } else if (dataField is Map<String, dynamic>) {
        return Business.fromJson(dataField);
      }
      return Business.fromJson(body);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> saveStep3({
    required String businessId,
    required BusinessLocationData location,
  }) async {
    try {
      await _dio.put('/businesses/$businessId', data: {
        'location': location.toJson(),
      });
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> saveStep4({
    required String businessId,
    required BusinessContactData contact,
    required List<BusinessHourData> hours,
  }) async {
    try {
      await _dio.put('/businesses/$businessId', data: {
        'contact': contact.toJson(),
        if (hours.isNotEmpty)
          'hours': hours.map((h) => h.toJson()).toList(),
      });
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> addVerificationDocument({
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

  Future<void> submitForReview(String businessId) async {
    try {
      await _dio.post('/businesses/$businessId/submit');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<dynamic>> listCountries() async {
    try {
      final r = await _dio.get('/locations/countries');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      return data;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<dynamic>> listRegions(String countryIsoCode) async {
    try {
      final r =
          await _dio.get('/locations/countries/$countryIsoCode/regions');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      return data;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<List<dynamic>> listCities(String regionId) async {
    try {
      final r = await _dio.get('/locations/regions/$regionId/cities');
      final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
          ? r.data['data'] as List
          : (r.data is List ? r.data as List : <dynamic>[]);
      return data;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Upload a file as a business verification document.
  /// Returns the created document metadata on success.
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
      final data = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      return data;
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