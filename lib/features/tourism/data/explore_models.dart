class ExploreCategory {
  final String key;
  final String label;
  final int count;
  final bool enabled;

  ExploreCategory({
    required this.key,
    required this.label,
    required this.count,
    required this.enabled,
  });

  factory ExploreCategory.fromJson(Map<String, dynamic> j) => ExploreCategory(
        key: j['key'] as String? ?? '',
        label: j['label'] as String? ?? '',
        count: j['count'] as int? ?? 0,
        enabled: j['enabled'] as bool? ?? true,
      );
}

class ExploreDestination {
  final String id;
  final String name;
  final String? slug;
  final String? description;
  final String? coverUrl;
  final String? categoryName;
  final String? countryName;
  final String? regionName;
  final String? cityName;
  final bool isFeatured;
  final bool familyFriendly;
  final String verificationStatus;
  final List<String> experienceTags;
  final double? latitude;
  final double? longitude;

  ExploreDestination({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    this.coverUrl,
    this.categoryName,
    this.countryName,
    this.regionName,
    this.cityName,
    this.isFeatured = false,
    this.familyFriendly = false,
    this.verificationStatus = 'registered',
    this.experienceTags = const [],
    this.latitude,
    this.longitude,
  });

  factory ExploreDestination.fromJson(Map<String, dynamic> j) =>
      ExploreDestination(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        slug: j['slug'] as String?,
        description: j['description'] as String?,
        coverUrl: j['coverUrl'] as String?,
        categoryName: j['categoryName'] as String?,
        countryName: j['countryName'] as String?,
        regionName: j['regionName'] as String?,
        cityName: j['cityName'] as String?,
        isFeatured: j['isFeatured'] as bool? ?? false,
        familyFriendly: j['familyFriendly'] as bool? ?? false,
        verificationStatus: j['verificationStatus'] as String? ?? 'registered',
        experienceTags: (j['experienceTags'] as List? ?? [])
            .map((e) => e.toString())
            .toList(),
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
      );
}

class ExploreFilterOption {
  final String value;
  final String label;

  ExploreFilterOption({required this.value, required this.label});

  factory ExploreFilterOption.fromJson(Map<String, dynamic> j) =>
      ExploreFilterOption(
        value: j['value'] as String? ?? '',
        label: j['label'] as String? ?? '',
      );
}

class ExploreFilterDefinition {
  final String key;
  final String label;
  final String inputType; // 'multi-select' | 'toggle' | 'single-select'
  final List<ExploreFilterOption> options;

  ExploreFilterDefinition({
    required this.key,
    required this.label,
    required this.inputType,
    this.options = const [],
  });

  factory ExploreFilterDefinition.fromJson(Map<String, dynamic> j) =>
      ExploreFilterDefinition(
        key: j['key'] as String? ?? '',
        label: j['label'] as String? ?? '',
        inputType: j['inputType'] as String? ?? 'multi-select',
        options: (j['options'] as List? ?? [])
            .map((e) =>
                ExploreFilterOption.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ExploreDestinationsResult {
  final List<ExploreDestination> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  ExploreDestinationsResult({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory ExploreDestinationsResult.fromJson(Map<String, dynamic> j) {
    final data = (j['data'] as Map<String, dynamic>?) ?? j;
    final items = (data['items'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ExploreDestination.fromJson)
        .toList();
    final pag = (data['pagination'] as Map<String, dynamic>?) ?? {};
    return ExploreDestinationsResult(
      items: items,
      page: pag['page'] as int? ?? 1,
      limit: pag['limit'] as int? ?? 20,
      total: pag['total'] as int? ?? items.length,
      totalPages: pag['totalPages'] as int? ?? 1,
    );
  }
}