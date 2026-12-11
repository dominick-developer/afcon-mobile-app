class BusinessProfile {
  final String? description;
  final String? website;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String? coverUrl;

  BusinessProfile({
    this.description,
    this.website,
    this.phone,
    this.email,
    this.logoUrl,
    this.coverUrl,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> j) => BusinessProfile(
    description: j['description'] as String?,
    website: j['website'] as String?,
    phone: j['phone'] as String?,
    email: j['email'] as String?,
    logoUrl: j['logoUrl'] as String?,
    coverUrl: j['coverUrl'] as String?,
  );
}

class BusinessVerification {
  final String id;
  final String documentType;
  final String status;
  final String submittedAt;

  BusinessVerification({
    required this.id,
    required this.documentType,
    required this.status,
    required this.submittedAt,
  });

  factory BusinessVerification.fromJson(Map<String, dynamic> j) =>
      BusinessVerification(
        id: j['id'] as String,
        documentType: j['documentType'] as String? ?? '',
        status: j['status'] as String? ?? 'pending',
        submittedAt: j['submittedAt'] as String? ?? '',
      );
}

class BusinessCategoryRef {
  final String id;
  final String name;

  BusinessCategoryRef({required this.id, required this.name});

  factory BusinessCategoryRef.fromJson(Map<String, dynamic> j) =>
      BusinessCategoryRef(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
      );
}

class Business {
  final String id;
  final String name;
  final String status; // PENDING | VERIFIED | REJECTED | SUSPENDED
  final String? registrationNumber;
  final DateTime createdAt;
  final BusinessProfile? profile;
  final List<BusinessVerification> verifications;
  final List<BusinessCategoryRef> categories;

  Business({
    required this.id,
    required this.name,
    required this.status,
    this.registrationNumber,
    required this.createdAt,
    this.profile,
    this.verifications = const [],
    this.categories = const [],
  });

  /// Profile completeness score 0–100
  int get completionPercent {
    int score = 0;
    if (name.isNotEmpty) score += 15;
    if (profile?.description?.isNotEmpty == true) score += 20;
    if (profile?.logoUrl?.isNotEmpty == true) score += 15;
    if (profile?.phone?.isNotEmpty == true) score += 10;
    if (profile?.email?.isNotEmpty == true) score += 10;
    if (profile?.website?.isNotEmpty == true) score += 10;
    if (categories.isNotEmpty) score += 10;
    if (verifications.isNotEmpty) score += 10;
    return score;
  }

  int get pendingVerifications =>
      verifications.where((v) => v.status == 'pending').length;

  factory Business.fromJson(Map<String, dynamic> j) {
    final createdRaw = j['createdAt'];
    final createdAt = createdRaw is String
        ? DateTime.tryParse(createdRaw) ?? DateTime.now()
        : DateTime.now();

    return Business(
      id: j['id'] as String,
      name: j['name'] as String? ?? '',
      status: j['status'] as String? ?? 'PENDING',
      registrationNumber: j['registrationNumber'] as String?,
      createdAt: createdAt,
      profile: j['profile'] is Map<String, dynamic>
          ? BusinessProfile.fromJson(j['profile'] as Map<String, dynamic>)
          : null,
      verifications: (j['verifications'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(BusinessVerification.fromJson)
          .toList(),
      categories: (j['categoryLinks'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .where((l) => l['category'] is Map<String, dynamic>)
          .map((l) =>
              BusinessCategoryRef.fromJson(l['category'] as Map<String, dynamic>))
          .toList(),
    );
  }
}