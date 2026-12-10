class ProductVariant {
  final String id, sku, name;
  final int priceMinor;
  final String currency;
  final int inStock;

  ProductVariant({
    required this.id, required this.sku, required this.name,
    required this.priceMinor, required this.currency, required this.inStock,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> j) => ProductVariant(
    id: j['id'], sku: j['sku'], name: j['name'],
    priceMinor: int.parse(j['priceMinor'].toString()),
    currency: j['currency'],
    inStock: j['inStock'] ?? 0,
  );

  String get priceLabel {
    final major = priceMinor ~/ 100;
    final minor = priceMinor % 100;
    return '$currency ${major.toString()}${minor > 0 ? ".${minor.toString().padLeft(2, "0")}" : ""}';
  }
}

class Product {
  final String id, name;
  final String? description, categoryName, businessName;
  final String businessId;
  final List<ProductVariant> variants;

  Product({
    required this.id, required this.name, this.description,
    this.categoryName, required this.businessId, required this.businessName,
    required this.variants,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'], name: j['name'], description: j['description'],
    categoryName: j['category']?['name'],
    businessId: j['business']?['id'] ?? j['businessId'],
    businessName: j['business']?['name'],
    variants: (j['variants'] as List).map((e) => ProductVariant.fromJson(e as Map<String, dynamic>)).toList(),
  );
}

class CartLine {
  final String id, variantId;
  final int quantity;
  final ProductVariant variant;
  final String productName, businessName;
  final int lineTotalMinor;

  CartLine({
    required this.id, required this.variantId, required this.quantity,
    required this.variant, required this.productName, required this.businessName,
    required this.lineTotalMinor,
  });

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
    id: j['id'], variantId: j['variantId'], quantity: j['quantity'],
    variant: ProductVariant.fromJson(j['variant'] as Map<String, dynamic>),
    productName: j['product']?['name'] ?? '',
    businessName: j['product']?['businessName'] ?? '',
    lineTotalMinor: int.parse(j['lineTotalMinor'].toString()),
  );
}

class Cart {
  final List<CartLine> items;
  final int subtotalMinor;
  final String? currency;

  Cart({required this.items, required this.subtotalMinor, this.currency});

  factory Cart.fromJson(Map<String, dynamic> j) => Cart(
    items: (j['items'] as List).map((e) => CartLine.fromJson(e as Map<String, dynamic>)).toList(),
    subtotalMinor: int.parse(j['subtotalMinor'].toString()),
    currency: j['currency'],
  );

  String get totalLabel => '${currency ?? ""} ${(subtotalMinor / 100).toStringAsFixed(0)}';
}

class Order {
  final String id, orderNumber, status, currencyCode;
  final int totalMinor;
  final DateTime createdAt;
  final List<CartLine> items;

  Order({
    required this.id, required this.orderNumber, required this.status,
    required this.currencyCode, required this.totalMinor, required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'], orderNumber: j['orderNumber'], status: j['status'],
    currencyCode: j['currencyCode'],
    totalMinor: int.parse(j['totalMinor'].toString()),
    createdAt: DateTime.parse(j['createdAt']),
    items: (j['items'] as List).map((e) => CartLine.fromJson(e as Map<String, dynamic>)).toList(),
  );

  String get totalLabel => '$currencyCode ${(totalMinor / 100).toStringAsFixed(0)}';
}
