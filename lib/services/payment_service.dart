import 'api_service.dart';
import 'auth_service.dart';

/// Layanan pembayaran Midtrans Sandbox.
class PaymentService {
  final ApiService _api;

  PaymentService({ApiService? api}) : _api = api ?? ApiService();

  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
    }
  }

  /// Membuat transaksi pembayaran untuk order [orderId].
  ///
  /// Response backend:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Transaksi pembayaran berhasil dibuat",
  ///   "data": {
  ///     "order_id": 1,
  ///     "order_code": "TN-...",
  ///     "total_price": 150000,
  ///     "snap_token": "...",
  ///     "snap_redirect_url": "https://..."
  ///   }
  /// }
  /// ```
  Future<Map<String, dynamic>> createPayment(int orderId) async {
    await _ensureToken();
    final response = await _api.post('/payments/$orderId');

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Respons pembayaran tidak valid dari server.');
    }

    return Map<String, dynamic>.from(data);
  }

  /// Mengecek status pembayaran untuk order [orderId].
  ///
  /// Response backend (bervariasi tergantung status):
  /// - pending: `{ success, message, data: { order_id, payment_status: "pending" } }`
  /// - final: `{ success, message, data: { order_id, payment_status, order_status } }`
  /// - sudah final di db: `{ success, message, data: { ...order fields... } }`
  Future<Map<String, dynamic>> checkPaymentStatus(int orderId) async {
    await _ensureToken();
    final response = await _api.get('/payments/$orderId/status');

    // Response bisa mengembalikan data di 'data' atau langsung di root
    final data = response['data'];
    if (data != null && data is Map) {
      return Map<String, dynamic>.from(data);
    }

    // fallback: kembalikan seluruh response
    return Map<String, dynamic>.from(response);
  }
}
