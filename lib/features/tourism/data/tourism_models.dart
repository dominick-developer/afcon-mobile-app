class DestinationCategory {
  final String id, name;
  DestinationCategory({required this.id, required this.name});
  factory DestinationCategory.fromJson(Map<String, dynamic> j) =>
    DestinationCategory(id: j['id'], name: j['name']);
}

class Destination {
  final String id, name;
  final String? description, coverUrl;
  final String countryName;
  final String? categoryName, categoryId;
  final double? latitude, longitude;
  final bool isFeatured;

  Destination({
    required this.id, required this.name, this.description, this.coverUrl,
    required this.countryName, this.categoryName, this.categoryId,
    this.latitude, this.longitude, this.isFeatured = false,
  });

  factory Destination.fromJson(Map<String, dynamic> j) => Destination(
    id: j['id'], name: j['name'], description: j['description'],
    coverUrl: j['coverUrl'],
    countryName: j['location']?['country']?['name'] ?? '',
    categoryName: j['category']?['name'],
    categoryId: j['category']?['id'],
    latitude: (j['location']?['latitude'] as num?)?.toDouble(),
    longitude: (j['location']?['longitude'] as num?)?.toDouble(),
    isFeatured: j['isFeatured'] ?? false,
  );
}

class BusinessCategory {
  final String id, name;
  BusinessCategory({required this.id, required this.name});
  factory BusinessCategory.fromJson(Map<String, dynamic> j) =>
    BusinessCategory(id: j['id'], name: j['name']);
}

class BusinessReview {
  final String id;
  final int rating;
  final String? comment;
  BusinessReview({required this.id, required this.rating, this.comment});
  factory BusinessReview.fromJson(Map<String, dynamic> j) =>
    BusinessReview(id: j['id'], rating: j['rating'], comment: j['comment']);
}

class Business {
  final String id, name, status;
  final String? description, phone, email;
  final String countryName;
  final List<BusinessReview> reviews;

  Business({
    required this.id, required this.name, required this.status,
    this.description, this.phone, this.email, required this.countryName,
    this.reviews = const [],
  });

  factory Business.fromJson(Map<String, dynamic> j) => Business(
    id: j['id'], name: j['name'], status: j['status'],
    description: j['profile']?['description'],
    phone: j['profile']?['phone'],
    email: j['profile']?['email'],
    countryName: j['country']?['name'] ?? '',
    reviews: (j['reviews'] as List? ?? [])
      .map((e) => BusinessReview.fromJson(e as Map<String, dynamic>)).toList(),
  );

  double get averageRating {
    if (reviews.isEmpty) return 0;
    return reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
  }
}
