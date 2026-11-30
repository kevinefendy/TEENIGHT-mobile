import '../config/api_config.dart';
import '../models/product_model.dart';
import '../models/product_variant_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// Layanan produk: mengambil daftar produk, detail produk, dan varian.
///
/// Semua endpoint produk membutuhkan autentikasi (Bearer JWT).
class ProductService {
  final ApiService _api;

  ProductService({ApiService? api}) : _api = api ?? ApiService();

  /// Memastikan ApiService menggunakan token JWT yang tersimpan.
  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
    }
  }

  /// Mengambil semua produk dari backend.
  ///
  /// Response backend:
  /// ```json
  /// {
  ///   "message": "Berhasil mengambil semua produk",
  ///   "data": [
  ///     { "id": 1, "name": "...", "price": 100000, "order_type": "ready_stock", ... }
  ///   ]
  /// }
  /// ```
  Future<List<ProductModel>> getProducts() async {
    await _ensureToken();
    final response = await _api.get('/products');

    final data = response['data'];
    if (data == null || data is! List) {
      throw ApiException('Data produk tidak valid dari server.');
    }

    return data
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil detail produk berdasarkan [id].
  Future<ProductModel> getProductById(int id) async {
    await _ensureToken();
    final response = await _api.get('/products/$id');

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Data detail produk tidak valid dari server.');
    }

    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  /// Mengambil semua varian produk berdasarkan [productId].
  Future<List<ProductVariantModel>> getVariants(int productId) async {
    await _ensureToken();
    final response = await _api.get('/products/$productId/variants');

    final data = response['data'];
    if (data == null || data is! List) {
      throw ApiException('Data varian produk tidak valid dari server.');
    }

    return data
        .map((e) => ProductVariantModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
