class BusinessWizardState {
  final String? businessId; // set after step 2 (first save)
  final int currentStep; // 1..5
  final String? name;
  final String? description;
  final String? registrationNumber;
  final List<String> categoryIds;
  final String? logoUrl;
  final int? yearEstablished;
  final BusinessLocationData? location;
  final BusinessContactData? contact;
  final List<BusinessHourData> hours;
  final int documentsCount;

  BusinessWizardState({
    this.businessId,
    this.currentStep = 1,
    this.name,
    this.description,
    this.registrationNumber,
    this.categoryIds = const [],
    this.logoUrl,
    this.yearEstablished,
    this.location,
    this.contact,
    this.hours = const [],
    this.documentsCount = 0,
  });

  BusinessWizardState copyWith({
    String? businessId,
    int? currentStep,
    String? name,
    String? description,
    String? registrationNumber,
    List<String>? categoryIds,
    String? logoUrl,
    int? yearEstablished,
    BusinessLocationData? location,
    BusinessContactData? contact,
    List<BusinessHourData>? hours,
    int? documentsCount,
  }) {
    return BusinessWizardState(
      businessId: businessId ?? this.businessId,
      currentStep: currentStep ?? this.currentStep,
      name: name ?? this.name,
      description: description ?? this.description,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      categoryIds: categoryIds ?? this.categoryIds,
      logoUrl: logoUrl ?? this.logoUrl,
      yearEstablished: yearEstablished ?? this.yearEstablished,
      location: location ?? this.location,
      contact: contact ?? this.contact,
      hours: hours ?? this.hours,
      documentsCount: documentsCount ?? this.documentsCount,
    );
  }
}

class BusinessLocationData {
  final String countryId;
  final String? cityId;
  final String address;
  final double? latitude;
  final double? longitude;

  BusinessLocationData({
    required this.countryId,
    this.cityId,
    required this.address,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'countryId': countryId,
        if (cityId != null) 'cityId': cityId,
        'address': address,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      };
}

class BusinessContactData {
  final String? phone;
  final String? email;
  final String? website;
  final String? whatsapp;

  BusinessContactData({
    this.phone,
    this.email,
    this.website,
    this.whatsapp,
  });

  Map<String, dynamic> toJson() => {
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (website != null && website!.isNotEmpty) 'website': website,
        if (whatsapp != null && whatsapp!.isNotEmpty) 'whatsapp': whatsapp,
      };
}

class BusinessHourData {
  final int dayOfWeek; // 0=Sun..6=Sat
  final String openingTime; // "09:00"
  final String closingTime; // "18:00"

  BusinessHourData({
    required this.dayOfWeek,
    required this.openingTime,
    required this.closingTime,
  });

  Map<String, dynamic> toJson() => {
        'dayOfWeek': dayOfWeek,
        'openingTime': openingTime,
        'closingTime': closingTime,
      };
}

class BusinessCategoryOption {
  final String id;
  final String name;

  BusinessCategoryOption({required this.id, required this.name});

  factory BusinessCategoryOption.fromJson(Map<String, dynamic> j) =>
      BusinessCategoryOption(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
      );
}