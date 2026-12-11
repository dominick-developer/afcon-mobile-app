// ── DIRECTIVES MUST BE AT TOP ──
import 'business_wizard_models.dart';

export 'business_wizard_models.dart'
    show BusinessLocationData, BusinessContactData, BusinessHourData;

// ── ENUMS + CLASSES ──
enum ProviderType {
  accommodation,
  tourism,
  tourGuide,
  transport,
  carRental,
  travelAgency,
  eventOrganizer,
  other;

  String get apiValue {
    switch (this) {
      case ProviderType.accommodation:
        return 'ACCOMMODATION';
      case ProviderType.tourism:
        return 'TOURISM';
      case ProviderType.tourGuide:
        return 'TOUR_GUIDE';
      case ProviderType.transport:
        return 'TRANSPORT';
      case ProviderType.carRental:
        return 'CAR_RENTAL';
      case ProviderType.travelAgency:
        return 'TRAVEL_AGENCY';
      case ProviderType.eventOrganizer:
        return 'EVENT_ORGANIZER';
      case ProviderType.other:
        return 'OTHER';
    }
  }

  String get label {
    switch (this) {
      case ProviderType.accommodation:
        return 'Accommodation';
      case ProviderType.tourism:
        return 'Tour Operator';
      case ProviderType.tourGuide:
        return 'Tour Guide';
      case ProviderType.transport:
        return 'Transport Services';
      case ProviderType.carRental:
        return 'Car Rental';
      case ProviderType.travelAgency:
        return 'Travel Agency';
      case ProviderType.eventOrganizer:
        return 'Event Organizer';
      case ProviderType.other:
        return 'Other Services';
    }
  }

  String get description {
    switch (this) {
      case ProviderType.accommodation:
        return 'Hotels, lodges, guest houses, apartments';
      case ProviderType.tourism:
        return 'Tour packages, safaris, guided experiences';
      case ProviderType.tourGuide:
        return 'Independent professional guides';
      case ProviderType.transport:
        return 'Taxis, shuttles, buses, transfers';
      case ProviderType.carRental:
        return 'Vehicle rental services';
      case ProviderType.travelAgency:
        return 'Travel booking and arrangement services';
      case ProviderType.eventOrganizer:
        return 'Event planning and management';
      case ProviderType.other:
        return 'Any other eligible service';
    }
  }

  static ProviderType? fromApi(String? value) {
    if (value == null) return null;
    for (final t in ProviderType.values) {
      if (t.apiValue == value) return t;
    }
    return null;
  }
}

class ProviderWizardState {
  final String? businessId;
  final int currentStep;
  final ProviderType? providerType;
  final String? name;
  final String? description;
  final String? registrationNumber;
  final Map<String, dynamic> providerDetails;
  final BusinessLocationData? location;
  final List<String> coverageAreas;
  final BusinessContactData? contact;
  final List<BusinessHourData> hours;

  ProviderWizardState({
    this.businessId,
    this.currentStep = 1,
    this.providerType,
    this.name,
    this.description,
    this.registrationNumber,
    this.providerDetails = const {},
    this.location,
    this.coverageAreas = const [],
    this.contact,
    this.hours = const [],
  });

  ProviderWizardState copyWith({
    String? businessId,
    int? currentStep,
    ProviderType? providerType,
    String? name,
    String? description,
    String? registrationNumber,
    Map<String, dynamic>? providerDetails,
    BusinessLocationData? location,
    List<String>? coverageAreas,
    BusinessContactData? contact,
    List<BusinessHourData>? hours,
  }) {
    return ProviderWizardState(
      businessId: businessId ?? this.businessId,
      currentStep: currentStep ?? this.currentStep,
      providerType: providerType ?? this.providerType,
      name: name ?? this.name,
      description: description ?? this.description,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      providerDetails: providerDetails ?? this.providerDetails,
      location: location ?? this.location,
      coverageAreas: coverageAreas ?? this.coverageAreas,
      contact: contact ?? this.contact,
      hours: hours ?? this.hours,
    );
  }
}