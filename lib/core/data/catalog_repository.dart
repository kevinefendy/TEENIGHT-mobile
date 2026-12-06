import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../models/collection.dart';
import '../models/product.dart';

class CatalogRepository {
  CatalogRepository({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
    }
  }

  Future<List<Collection>> getCollections() async {
    await _ensureToken();
    final response = await _api.get('/collections');
    final data = response['data'];
    if (data is! List) throw ApiException('Data koleksi tidak valid.');
    final collections = data.map((e) => Collection.fromApi(e as Map<String, dynamic>)).toList();

    // Hitung jumlah produk per koleksi dari endpoint produk.
    try {
      final products = await getProducts();
      final counts = <String, int>{};
      for (final p in products) {
        counts[p.collectionId] = (counts[p.collectionId] ?? 0) + 1;
      }
      return collections
          .map((c) => Collection(id: c.id, name: c.name, subtitle: c.subtitle, productCount: counts[c.id] ?? c.productCount))
          .toList();
    } catch (_) {
      return collections;
    }
  }

  Future<List<Product>> getProducts({String? collectionId}) async {
    await _ensureToken();
    final response = await _api.get('/products');
    final data = response['data'];
    if (data is! List) throw ApiException('Data produk tidak valid.');
    var products = data.map((e) => Product.fromApi(e as Map<String, dynamic>)).toList();
    if (collectionId != null && collectionId.isNotEmpty) {
      products = products.where((p) => p.collectionId == collectionId).toList();
    }
    return products;
  }

  Future<Product> getProductDetail(String id) async {
    await _ensureToken();
    final response = await _api.get('/products/$id');
    final data = response['data'];
    if (data is! Map<String, dynamic>) throw ApiException('Data detail produk tidak valid.');

    // Ambil varian untuk ukuran/stok
    List<String> sizes = const [];
    List<String> unavailable = const [];
    List<ProductVariant> variants = const [];
    int stock = 0;
    try {
      final vRes = await _api.get('/products/$id/variants');
      final vData = vRes['data'];
      if (vData is List) {
        variants = vData.whereType<Map<String, dynamic>>().map(ProductVariant.fromApi).toList();
        sizes = variants.map((v) => v.size).where((s) => s.isNotEmpty).toList();
        unavailable = variants.where((v) => v.stock <= 0).map((v) => v.size).where((s) => s.isNotEmpty).toList();
        stock = variants.fold<int>(0, (sum, v) => sum + v.stock);
      }
    } catch (_) {
      // Jika varian gagal dimuat, tetap tampilkan produk.
    }

    return Product.fromApi(data, sizes: sizes, unavailableSizes: unavailable, stock: stock, variants: variants);
  }
}