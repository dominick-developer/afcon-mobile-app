class TransportCategory {
  final String id, name;
  TransportCategory({required this.id, required this.name});
  factory TransportCategory.fromJson(Map<String, dynamic> j) =>
    TransportCategory(id: j['id'], name: j['name']);
}

class TransportServiceItem {
  final String id, serviceName;
  final int basePriceMinor;
  final String currency;
  TransportServiceItem({required this.id, required this.serviceName, required this.basePriceMinor, required this.currency});
  factory TransportServiceItem.fromJson(Map<String, dynamic> j) => TransportServiceItem(
    id: j['id'], serviceName: j['serviceName'],
    basePriceMinor: int.parse(j['basePriceMinor'].toString()),
    currency: j['currencyCode'] ?? 'TZS',
  );
  String get priceLabel => '$currency ${(basePriceMinor / 100).toStringAsFixed(0)}';
}

class TransportProvider {
  final String id, providerType, businessName;
  final String? description, phone;
  final List<String> serviceAreas;
  final List<TransportServiceItem> services;

  TransportProvider({
    required this.id, required this.providerType, required this.businessName,
    this.description, this.phone, required this.serviceAreas, required this.services,
  });

  factory TransportProvider.fromJson(Map<String, dynamic> j) => TransportProvider(
    id: j['id'], providerType: j['providerType'] ?? '',
    businessName: j['business']?['name'] ?? '',
    description: j['description'], phone: j['phone'],
    serviceAreas: (j['serviceAreas'] as List?)?.map((e) => e.toString()).toList() ?? [],
    services: (j['services'] as List? ?? []).map((e) => TransportServiceItem.fromJson(e as Map<String, dynamic>)).toList(),
  );
}

class TransportRequest {
  final String id, status, pickupLocation, destinationLocation, currency;
  final int passengers;
  final DateTime pickupAt, createdAt;
  final int? quotedPriceMinor;

  TransportRequest({
    required this.id, required this.status,
    required this.pickupLocation, required this.destinationLocation,
    required this.passengers, required this.pickupAt, required this.createdAt,
    required this.currency, this.quotedPriceMinor,
  });

  factory TransportRequest.fromJson(Map<String, dynamic> j) => TransportRequest(
    id: j['id'], status: j['status'],
    pickupLocation: j['pickupLocation'], destinationLocation: j['destinationLocation'],
    passengers: j['passengers'] ?? 1,
    pickupAt: DateTime.parse(j['pickupAt']),
    createdAt: DateTime.parse(j['createdAt']),
    currency: j['currencyCode'] ?? 'TZS',
    quotedPriceMinor: j['quotedPriceMinor'] != null ? int.tryParse(j['quotedPriceMinor'].toString()) : null,
  );

  String get priceLabel => quotedPriceMinor != null
    ? '$currency ${(quotedPriceMinor! / 100).toStringAsFixed(0)}'
    : 'Bei inasubiri';
}
