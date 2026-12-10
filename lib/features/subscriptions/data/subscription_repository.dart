import '../../../core/api/api_client.dart';
import 'subscription_models.dart';

class SubscriptionRepository {
  final _dio = ApiClient.instance.dio;

  Future<List<SubscriptionPlan>> listPlans(String isoCode) async {
    final r = await _dio.get('/subscriptions/plans/$isoCode');
    return (r.data['data'] as List).map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CheckoutResult> checkout({required String businessId, required String planId}) async {
    final r = await _dio.post('/subscriptions/checkout', data: {
      'businessId': businessId, 'planId': planId,
    });
    return CheckoutResult.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<void> simulateMockPayment(String paymentId) async {
    await _dio.post('/payments/$paymentId/mock-pay');
  }

  Future<Map<String, dynamic>?> getMySubscription(String businessId) async {
    final r = await _dio.get('/subscriptions/business/$businessId');
    return (r.data['data'] as Map?)?.cast<String, dynamic>();
  }

  Future<List<Invoice>> listInvoices(String businessId) async {
    final r = await _dio.get('/subscriptions/business/$businessId/invoices');
    return (r.data['data'] as List).map((e) => Invoice.fromJson(e as Map<String, dynamic>)).toList();
  }
}
