class AccommodationUnit {
  final String id, unitName;
  final int capacity;
  final int? priceMinor;
  final String? currency;

  AccommodationUnit({
    required this.id, required this.unitName, required this.capacity,
    this.priceMinor, this.currency,
  });

  factory AccommodationUnit.fromJson(Map<String, dynamic> j) => AccommodationUnit(
    id: j['id'], unitName: j['unitName'] ?? j['unit_name'] ?? '',
    capacity: j['capacity'] ?? 2,
    priceMinor: (j['rates'] as List?)?.isNotEmpty == true
      ? int.tryParse((j['rates'][0]['priceMinor'] ?? '0').toString())
      : null,
    currency: (j['rates'] as List?)?.isNotEmpty == true ? j['rates'][0]['currencyCode'] : null,
  );

  String get priceLabel => priceMinor != null
    ? '${currency ?? "TZS"} ${(priceMinor! / 100).toStringAsFixed(0)}/usiku'
    : 'Bei haipo';
}

class Accommodation {
  final String id, name;
  final String? description, address;
  final String businessName;
  final List<AccommodationUnit> units;
  final int? startingPriceMinor;
  final String? currency;

  Accommodation({
    required this.id, required this.name, this.description, this.address,
    required this.businessName, required this.units,
    this.startingPriceMinor, this.currency,
  });

  factory Accommodation.fromJson(Map<String, dynamic> j) => Accommodation(
    id: j['id'], name: j['name'], description: j['description'], address: j['address'],
    businessName: j['business']?['name'] ?? '',
    units: (j['units'] as List? ?? []).map((e) => AccommodationUnit.fromJson(e as Map<String, dynamic>)).toList(),
    startingPriceMinor: j['startingPriceMinor'] != null
      ? int.tryParse(j['startingPriceMinor'].toString())
      : (j['units'] as List?)?.isNotEmpty == true && (j['units'][0]['rates'] as List?)?.isNotEmpty == true
        ? int.tryParse((j['units'][0]['rates'][0]['priceMinor'] ?? '0').toString())
        : null,
    currency: j['currency'],
  );

  String get startingLabel => startingPriceMinor != null
    ? 'Kuanzia ${currency ?? "TZS"} ${(startingPriceMinor! / 100).toStringAsFixed(0)}'
    : 'Bei haipo';
}

class Booking {
  final String id, status, currencyCode;
  final int totalMinor;
  final DateTime createdAt;
  final String accommodationName, unitName;
  final DateTime startDate, endDate;
  final int guests;

  Booking({
    required this.id, required this.status, required this.currencyCode,
    required this.totalMinor, required this.createdAt,
    required this.accommodationName, required this.unitName,
    required this.startDate, required this.endDate, required this.guests,
  });

  factory Booking.fromJson(Map<String, dynamic> j) {
    final item = (j['items'] as List?)?.isNotEmpty == true ? j['items'][0] : null;
    return Booking(
      id: j['id'], status: j['status'], currencyCode: j['currencyCode'],
      totalMinor: int.parse(j['totalMinor'].toString()),
      createdAt: DateTime.parse(j['createdAt']),
      accommodationName: item?['unit']?['accommodation']?['name'] ?? '',
      unitName: item?['unit']?['unitName'] ?? '',
      startDate: item != null ? DateTime.parse(item['startDate']) : DateTime.now(),
      endDate: item != null ? DateTime.parse(item['endDate']) : DateTime.now(),
      guests: item?['guests'] ?? 1,
    );
  }

  String get totalLabel => '$currencyCode ${(totalMinor / 100).toStringAsFixed(0)}';
}
