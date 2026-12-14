import '../../../core/api/api_client.dart';
import 'tourism_models.dart';

// ============================================================
// ADDITIONAL MODELS
// ============================================================

class CountryDetail {
  final String isoCode, name, currency;
  final List<Destination> destinations;
  final List<dynamic> businesses;
  final List<dynamic> events;
  final List<dynamic> guides;

  CountryDetail({
    required this.isoCode,
    required this.name,
    required this.currency,
    required this.destinations,
    required this.businesses,
    required this.events,
    required this.guides,
  });
}

class TourGuide {
  final String id, name;
  final String? biography, photoUrl, contactPhone;
  final List<String> languages, serviceAreas;
  final String verificationStatus;

  TourGuide({
    required this.id,
    required this.name,
    this.biography,
    this.photoUrl,
    this.contactPhone,
    required this.languages,
    required this.serviceAreas,
    required this.verificationStatus,
  });

  factory TourGuide.fromJson(Map<String, dynamic> j) => TourGuide(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    biography: j['biography'] as String?,
    photoUrl: j['photoUrl'] as String?,
    contactPhone: j['contactPhone'] as String?,
    languages: (j['languages'] as List?)?.map((e) => e.toString()).toList() ?? [],
    serviceAreas: (j['serviceAreas'] as List?)?.map((e) => e.toString()).toList() ?? [],
    verificationStatus: j['verificationStatus'] as String? ?? 'pending',
  );
}

// ============================================================
// REPOSITORY
// ============================================================

class TourismRepository {
  final _dio = ApiClient.instance.dio;

  // ---------- Categories ----------
  Future<List<DestinationCategory>> getCategories() async {
    final r = await _dio.get('/destinations/categories');
    return (r.data['data'] as List)
        .map((e) => DestinationCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }
  // ---------- Countries (for Featured section) ----------
  Future<List<Map<String, dynamic>>> listCountries() async {
    final r = await _dio.get('/locations/countries');
    final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
        ? r.data['data'] as List
        : (r.data is List ? r.data as List : <dynamic>[]);
    return data.whereType<Map<String, dynamic>>().toList();
  }

  // ---------- Destinations by Country ISO (for Featured section) ----------
  Future<List<Destination>> listDestinationsByCountry({
    required String countryIsoCode,
    String? search,
    int limit = 10,
  }) async {
    final countries = await listCountries();
    final country = countries.firstWhere(
      (c) => c['isoCode'] == countryIsoCode.toUpperCase(),
      orElse: () => <String, dynamic>{},
    );
    if (country.isEmpty) return [];

    final r = await _dio.get('/destinations', queryParameters: {
      'countryId': country['id'],
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final data = (r.data is Map<String, dynamic> && r.data['data'] is List)
        ? r.data['data'] as List
        : (r.data is List ? r.data as List : <dynamic>[]);
    return data
        .whereType<Map<String, dynamic>>()
        .take(limit)
        .map(Destination.fromJson)
        .toList();
  }
  // ---------- Destinations ----------
  Future<List<Destination>> list({
    String? countryId,
    String? categoryId,
    String? search,
  }) async {
    final r = await _dio.get('/destinations', queryParameters: {
      if (countryId != null) 'countryId': countryId,
      if (categoryId != null) 'categoryId': categoryId,
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List)
        .map((e) => Destination.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Destination> getDestination(String id) async {
    final r = await _dio.get('/destinations/$id');
    return Destination.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Destination>> getFavorites() async {
    final r = await _dio.get('/destinations/favorites/me');
    return (r.data['data'] as List)
        .map((e) => Destination.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(String id) => _dio.post('/destinations/$id/favorite');
  Future<void> removeFavorite(String id) => _dio.delete('/destinations/$id/favorite');

  // ---------- Businesses ----------
  Future<List<BusinessCategory>> getBusinessCategories() async {
    final r = await _dio.get('/businesses/categories');
    return (r.data['data'] as List)
        .map((e) => BusinessCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Business>> listBusinesses({String? search}) async {
    final r = await _dio.get('/businesses', queryParameters: {
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List)
        .map((e) => Business.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Business> getBusiness(String id) async {
    final r = await _dio.get('/businesses/$id');
    return Business.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Business>> getMyBusinesses() async {
    final r = await _dio.get('/businesses/me');
    return (r.data['data'] as List)
        .map((e) => Business.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Business> registerBusiness({
    required String name,
    required String countryCode,
    String? description,
    String? phone,
    String? email,
  }) async {
    final r = await _dio.post('/businesses', data: {
      'name': name,
      'countryCode': countryCode,
      if (description != null) 'description': description,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
    });
    return Business.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<void> submitVerification(
    String businessId, {
    required String documentType,
    required String documentReference,
  }) async {
    await _dio.post('/businesses/$businessId/verification', data: {
      'documentType': documentType,
      'documentReference': documentReference,
    });
  }

  Future<void> addReview(String businessId, int rating, String? comment) async {
    await _dio.post('/businesses/$businessId/reviews', data: {
      'rating': rating,
      if (comment != null) 'comment': comment,
    });
  }

  // ---------- Tour Guides ----------
  Future<List<TourGuide>> listTourGuides({String? search}) async {
    final r = await _dio.get('/tour-guides', queryParameters: {
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List)
        .map((e) => TourGuide.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TourGuide> getTourGuide(String id) async {
    final r = await _dio.get('/tour-guides/$id');
    return TourGuide.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  // ---------- Country Details (aggregated) ----------
  Future<CountryDetail> getCountryDetails(String isoCode) async {
    final results = await Future.wait([
      _dio.get('/countries/$isoCode'),
      _dio.get('/destinations'),
      _dio.get('/businesses'),
      _dio.get('/events'),
      _dio.get('/tour-guides'),
    ]);

    final country = (results[0].data['data'] as Map<String, dynamic>);
    final countryName = country['name'] as String? ?? isoCode;
    final currency = country['currencyCode'] as String? ?? '';

    final allDests = (results[1].data['data'] as List)
        .map((e) => Destination.fromJson(e as Map<String, dynamic>))
        .toList();

    final countryDests = allDests.where((d) => d.countryName == countryName).toList();

    final allBiz = results[2].data['data'] as List? ?? [];
    final countryBiz = allBiz.where((b) {
      if (b is! Map) return false;
      final c = b['country'];
      if (c is Map) return c['name'] == countryName;
      return false;
    }).toList();

    final allEvents = results[3].data['data'] as List? ?? [];
    final allGuides = results[4].data['data'] as List? ?? [];

    return CountryDetail(
      isoCode: country['isoCode'] as String? ?? isoCode,
      name: countryName,
      currency: currency,
      destinations: countryDests,
      businesses: countryBiz.take(5).toList(),
      events: allEvents.take(5).toList(),
      guides: allGuides.take(5).toList(),
    );
  }
}
