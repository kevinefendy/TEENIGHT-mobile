import '../config/api_config.dart';
import '../models/collection_model.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// Layanan koleksi produk.
///
/// Semua endpoint koleksi membutuhkan autentikasi (Bearer JWT).
class CollectionService {
  final ApiService _api;

  CollectionService({ApiService? api}) : _api = api ?? ApiService();

  Future<void> _ensureToken() async {
    final token = await AuthService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      _api.setToken(token);
    }
  }

  /// Mengambil semua koleksi dari backend.
  ///
  /// Response backend:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Berhasil mengambil semua koleksi",
  ///   "data": [
  ///     { "id": 1, "name": "...", "description": "..." }
  ///   ]
  /// }
  /// ```
  Future<List<CollectionModel>> getCollections() async {
    await _ensureToken();
    final response = await _api.get('/collections');

    final data = response['data'];
    if (data == null || data is! List) {
      throw ApiException('Data koleksi tidak valid dari server.');
    }

    return data
        .map((e) => CollectionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
