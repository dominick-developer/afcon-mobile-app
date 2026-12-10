import '../../../core/api/api_client.dart';
import 'marketplace_models.dart';

class MarketplaceRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<Product>> listProducts({String? search}) async {
    final r = await _dio.get('/marketplace/products', queryParameters: {
      if (search != null) 'search': search,
    });
    return (r.data['data'] as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> getProduct(String id) async {
    final r = await _dio.get('/marketplace/products/$id');
    return Product.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Cart> getCart() async {
    final r = await _dio.get('/marketplace/cart');
    return Cart.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Cart> addToCart(String variantId, int quantity) async {
    final r = await _dio.post('/marketplace/cart/items', data: {
      'variantId': variantId, 'quantity': quantity,
    });
    return Cart.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Cart> updateCartItem(String itemId, int quantity) async {
    final r = await _dio.patch('/marketplace/cart/items/$itemId', data: { 'quantity': quantity });
    return Cart.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Cart> removeCartItem(String itemId) async {
    final r = await _dio.delete('/marketplace/cart/items/$itemId');
    return Cart.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<Order> createOrder(List<Map<String, dynamic>> items, {String? deliveryAddress}) async {
    final r = await _dio.post('/marketplace/orders', data: {
      'items': items,
      if (deliveryAddress != null) 'deliveryAddress': deliveryAddress,
    });
    return Order.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Order>> myOrders() async {
    final r = await _dio.get('/marketplace/orders');
    return (r.data['data'] as List).map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Order> getOrder(String id) async {
    final r = await _dio.get('/marketplace/orders/$id');
    return Order.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  // Seller
  Future<List<Map<String, dynamic>>> myBusinesses() async {
    final r = await _dio.get('/seller/businesses');
    return (r.data['data'] as List).cast<Map<String, dynamic>>();
  }

  Future<List<Product>> sellerProducts(String businessId) async {
    final r = await _dio.get('/seller/businesses/$businessId/products');
    return (r.data['data'] as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> sellerUpdateInventory(String variantId, int quantity) async {
    await _dio.patch('/seller/inventory/$variantId', data: { 'quantity': quantity });
  }

  Future<List<Order>> sellerOrders(String businessId) async {
    final r = await _dio.get('/seller/businesses/$businessId/orders');
    return (r.data['data'] as List).map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> sellerUpdateOrderStatus(String orderId, String status) async {
    await _dio.patch('/seller/orders/$orderId/status', data: { 'status': status });
  }
}
