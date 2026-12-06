import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../models/order.dart';

class OrderRepository {
  OrderRepository({ApiService? api}) : _api = api ?? ApiService();
  final ApiService _api;

  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) _api.setToken(token);
  }

  Future<List<Order>> getMyOrders() async {
    await _ensureToken();
    final response = await _api.get('/orders/my-orders');
    final data = response['data'];
    if (data is! List) throw ApiException('Data pesanan tidak valid.');
    return data.whereType<Map<String, dynamic>>().map(Order.fromApi).toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required String shippingAddress,
    required List<Map<String, dynamic>> items,
  }) async {
    await _ensureToken();
    final response = await _api.post('/orders', body: {
      'shipping_address': shippingAddress,
      'items': items,
    });
    final data = response['data'];
    if (data is! Map<String, dynamic>) throw ApiException('Respons pembuatan pesanan tidak valid.');
    return data;
  }
}

