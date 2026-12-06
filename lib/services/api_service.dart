import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Kesalahan yang dikembalikan oleh [ApiService] saat gagal memanggil API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() {
    return 'ApiException: $message${statusCode != null ? ' (status $statusCode)' : ''}';
  }
}

/// Klien HTTP terpusat untuk berkomunikasi dengan backend TEENIGHT.
///
/// Semua permintaan dilalui melalui sini agar base URL, header Authorization
/// (Bearer JWT), dan penanganan status code konsisten di seluruh aplikasi.
class ApiService {
  final http.Client _client;
  String? _token;

  ApiService({
    http.Client? client,
    this._token,
  }) : _client = client ?? http.Client();

  /// Menyimpan/mengganti token JWT yang akan disertakan di setiap permintaan.
  void setToken(String? token) {
    _token = token;
  }

  /// Menghapus token JWT yang disimpan.
  void clearToken() {
    _token = null;
  }

  Map<String, String> _headers({Map<String, String>? extra}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    headers.addAll(extra ?? {});
    return headers;
  }

  /// Menggabungkan [baseUrl] dengan [path] dan memastikan tidak ada double slash.
  Uri _uri(String path) {
    final base = ApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final p = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$p');
  }

  /// Menangani respons HTTP: lempar [ApiException] jika status tidak berhasil,
  /// jika tidak kembalikan body JSON yang sudah di-parse.
  Future<Map<String, dynamic>> _handle(http.Response response) async {
    final body = response.body;
    final decoded = _decodeJson(body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Map<String, dynamic>.from(decoded ?? {});
    }

    final extracted = _extractMessage(decoded);
    final message =
        extracted.isNotEmpty ? extracted : 'Terjadi kesalahan (status ${response.statusCode})';
    throw ApiException(message, response.statusCode);
  }

  dynamic _decodeJson(String? body) {
    if (body == null || body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  String _extractMessage(dynamic decoded) {
    if (decoded == null || decoded is! Map) return '';
    final message = decoded['message'];
    if (message is String && message.isNotEmpty) return message;
    return '';
  }

  /// GET [path] dengan header default.
  Future<Map<String, dynamic>> get(String path,
      {Map<String, String>? headers}) async {
    final response = await _client.get(
      _uri(path),
      headers: _headers(extra: headers),
    );
    return _handle(response);
  }

  /// POST [path] dengan [body] dikirim sebagai JSON.
  Future<Map<String, dynamic>> post(String path,
      {Map<String, dynamic>? body, Map<String, String>? headers}) async {
    final response = await _client.post(
      _uri(path),
      headers: _headers(extra: headers),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(response);
  }

  /// PATCH [path] dengan [body] dikirim sebagai JSON.
  Future<Map<String, dynamic>> patch(String path,
      {Map<String, dynamic>? body, Map<String, String>? headers}) async {
    final response = await _client.patch(
      _uri(path),
      headers: _headers(extra: headers),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(response);
  }

  /// DELETE [path].
  Future<Map<String, dynamic>> delete(String path,
      {Map<String, String>? headers}) async {
    final response = await _client.delete(
      _uri(path),
      headers: _headers(extra: headers),
    );
    return _handle(response);
  }

  /// POST [path] sebagai `multipart/form-data`.
  ///
  /// Dipakai untuk upload gambar produk: [fields] berisi data teks
  /// (angka dikirim sebagai String, backend mengonversinya sendiri) dan
  /// [file] adalah berkas gambar beserta [fileName]-nya.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    List<http.MultipartFile> files = const [],
    Map<String, String>? headers,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path));
    request.headers.addAll(_authOnly(extra: headers));
    request.fields.addAll(fields);
    for (final file in files) {
      request.files.add(file);
    }
    return _send(request);
  }

  /// PATCH [path] sebagai `multipart/form-data` (sama seperti [postMultipart]).
  Future<Map<String, dynamic>> patchMultipart(
    String path, {
    Map<String, String> fields = const {},
    List<http.MultipartFile> files = const [],
    Map<String, String>? headers,
  }) async {
    final request = http.MultipartRequest('PATCH', _uri(path));
    request.headers.addAll(_authOnly(extra: headers));
    request.fields.addAll(fields);
    for (final file in files) {
      request.files.add(file);
    }
    return _send(request);
  }

  /// Header untuk multipart: HANYA Authorization + Accept.
  /// `Content-Type` tidak disertakan agar `http` menghitung boundary-nya
  /// sendiri (jika diset manual, body akan rusak dan server 400).
  Map<String, String> _authOnly({Map<String, String>? extra}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    headers.addAll(extra ?? {});
    return headers;
  }

  /// Mengirim [request] dan mengolah responsnya seperti `_handle`.
  Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    return _handle(response);
  }
}
