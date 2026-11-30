import '../models/order_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// Layanan pesanan: buat pesanan dan ambil riwayat pesanan customer.
class OrderService {
  final ApiService _api;

  OrderService({ApiService? api}) : _api = api ?? ApiService();

  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
    }
  }

  /// Membuat pesanan baru.
  ///
  /// Response backend:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Pesanan berhasil dibuat",
  ///   "data": {
  ///     "order": { "id": ..., "order_code": ..., ... },
  ///     "items": [...],
  ///     "total_price": 150000
  ///   }
  /// }
  /// ```
  Future<Map<String, dynamic>> createOrder({
    required String shippingAddress,
    required List<Map<String, dynamic>> items,
  }) async {
    await _ensureToken();
    final response = await _api.post(
      '/orders',
      body: {
        'shipping_address': shippingAddress,
        'items': items,
      },
    );

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Respons buat pesanan tidak valid dari server.');
    }

    return Map<String, dynamic>.from(data);
  }

  /// Mengambil riwayat pesanan milik customer yang sedang login.
  ///
  /// Response backend:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Berhasil mengambil riwayat pesanan",
  ///   "total": 2,
  ///   "data": [ ... ]
  /// }
  /// ```
  Future<List<OrderModel>> getMyOrders() async {
    await _ensureToken();
    final response = await _api.get('/orders/my-orders');

    final data = response['data'];
    if (data == null || data is! List) {
      throw ApiException('Data riwayat pesanan tidak valid dari server.');
    }

    return data
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil detail pesanan berdasarkan [id].
  ///
  /// Endpoint: GET /api/v1/orders/:id (admin/cashier only di backend saat ini).
  /// Untuk customer kita pakai data dari my-orders atau detail dari create.
  /// Jika diperlukan akses customer, perlu penyesuaian backend.
  Future<OrderModel> getOrderDetail(int id) async {
    await _ensureToken();
    final response = await _api.get('/orders/$id');

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Data detail pesanan tidak valid dari server.');
    }

    return OrderModel.fromJson(data as Map<String, dynamic>);
  }
}
