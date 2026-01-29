import '../models/order_models.dart';
import '../core/api_constants.dart';
import 'base_api_service.dart';

class OrderApiService {
  static Future<List<Order>> getOrders({String? status}) async {
    String url = ApiConstants.orders;
    if (status != null) url += '?status=$status';
    final response = await BaseApiService.get(url);
    final List data = response['data'] ?? [];
    return data.map((e) => Order.fromJson(e)).toList();
  }

  static Future<Order> getOrderDetails(String orderId) async {
    final response = await BaseApiService.get('${ApiConstants.orders}/$orderId');
    return Order.fromJson(response['data']);
  }

  static Future<Order> placeOrder({
    required String mode,
    required String addressId,
    required String paymentMethod,
    String? sessionId,
    String? notes,
  }) async {
    final response = await BaseApiService.post(ApiConstants.orders, {
      'mode': mode,
      'addressId': addressId,
      'paymentMethod': paymentMethod,
      if (sessionId != null) 'sessionId': sessionId,
      if (notes != null) 'notes': notes,
    });
    return Order.fromJson(response['data']);
  }

  static Future<String> createBuyNowSession({
    required String productId,
    required String variantId,
    required int qty,
  }) async {
    final response = await BaseApiService.post(ApiConstants.checkoutBuyNow, {
      'productId': productId,
      'variantId': variantId,
      'qty': qty,
    });
    return response['data']['_id'];
  }

  static Future<Map<String, dynamic>> getCheckoutSession() async {
    final response = await BaseApiService.get(ApiConstants.checkoutSession);
    return response['data'];
  }

  static Future<Map<String, dynamic>> getCheckoutSummary({required String mode, String? sessionId}) async {
    String url = '${ApiConstants.checkoutSummary}?mode=$mode';
    if (sessionId != null) url += '&sessionId=$sessionId';
    final response = await BaseApiService.get(url);
    return response['data'];
  }

  static Future<Order> cancelOrder(String orderId) async {
    final response = await BaseApiService.post('${ApiConstants.orders}/$orderId/cancel', {});
    return Order.fromJson(response['data']);
  }

  static Future<Map<String, dynamic>> trackOrder(String orderId) async {
    final response = await BaseApiService.get('${ApiConstants.orders}/$orderId/tracking');
    return response['data'];
  }
}
