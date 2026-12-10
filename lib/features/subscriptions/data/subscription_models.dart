class SubscriptionPlan {
  final String id, name, currency, billingPeriod;
  final int priceMinor;
  final Map<String, dynamic> features;

  SubscriptionPlan({
    required this.id, required this.name, required this.currency,
    required this.billingPeriod, required this.priceMinor, required this.features,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> j) => SubscriptionPlan(
    id: j['id'], name: j['name'], currency: j['currency'],
    billingPeriod: j['billingPeriod'],
    priceMinor: int.parse(j['priceMinor'].toString()),
    features: (j['features'] as Map?)?.cast<String, dynamic>() ?? {},
  );

  String get priceLabel => priceMinor == 0
    ? 'Bure'
    : '$currency ${(priceMinor / 100).toStringAsFixed(0)}/$billingPeriod';
}

class BusinessSubscription {
  final String id, status;
  final String planName;
  final DateTime? startAt, endAt;

  BusinessSubscription({
    required this.id, required this.status, required this.planName,
    this.startAt, this.endAt,
  });

  factory BusinessSubscription.fromJson(Map<String, dynamic> j) => BusinessSubscription(
    id: j['id'], status: j['status'],
    planName: j['plan']?['name'] ?? '',
    startAt: j['startAt'] != null ? DateTime.parse(j['startAt']) : null,
    endAt: j['endAt'] != null ? DateTime.parse(j['endAt']) : null,
  );
}

class Invoice {
  final String id, status, currency, planName;
  final int amountMinor;
  final DateTime createdAt;
  final DateTime? paidAt;

  Invoice({
    required this.id, required this.status, required this.currency,
    required this.amountMinor, required this.createdAt, this.paidAt,
    required this.planName,
  });

  factory Invoice.fromJson(Map<String, dynamic> j) => Invoice(
    id: j['id'], status: j['status'], currency: j['currency'],
    amountMinor: int.parse(j['amountMinor'].toString()),
    createdAt: DateTime.parse(j['createdAt']),
    paidAt: j['paidAt'] != null ? DateTime.parse(j['paidAt']) : null,
    planName: j['planName'] ?? '',
  );

  String get amountLabel => '$currency ${(amountMinor / 100).toStringAsFixed(0)}';
}

class CheckoutResult {
  final bool requiresPayment, activated;
  final String? paymentId, providerReference, subscriptionId, amountMinor, currency;

  CheckoutResult({
    required this.requiresPayment, required this.activated,
    this.paymentId, this.providerReference, this.subscriptionId,
    this.amountMinor, this.currency,
  });

  factory CheckoutResult.fromJson(Map<String, dynamic> j) => CheckoutResult(
    requiresPayment: j['requiresPayment'] ?? false,
    activated: j['activated'] ?? false,
    paymentId: j['paymentId'],
    providerReference: j['providerReference'],
    subscriptionId: j['subscriptionId'],
    amountMinor: j['amountMinor']?.toString(),
    currency: j['currency'],
  );
}
