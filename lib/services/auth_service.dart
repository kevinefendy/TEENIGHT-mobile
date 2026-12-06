import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

const String _tokenKey = 'teenight_auth_token';
const String _userKey = 'teenight_auth_user';

/// Layanan autentikasi: login, registrasi, logout, dan penyimpanan JWT.
///
/// Token dan data user disimpan ke [SharedPreferences] sehingga aplikasi
/// tetap terautentikasi setelah ditutup dan dibuka kembali.
///
/// [userNotifier] memberitahukan pelamar (mis. [AuthWrapper]) kapan status
/// login berubah tanpa perlu paket manajemen state tambahan.
class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService();

  final ApiService _api;

  /// Notifier status login. Nilai non-null berarti pengguna sudah terautentikasi.
  final ValueNotifier<UserModel?> userNotifier = ValueNotifier<UserModel?>(null);

  AuthService({ApiService? api}) : _api = api ?? ApiService();

  /// Apakah terdapat token JWT yang tersimpan saat ini.
  Future<bool> get isLoggedIn async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Mendapatkan token JWT yang tersimpan, atau `null` jika belum ada.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Mendapatkan data user yang tersimpan, atau `null` jika belum ada.
  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userKey);
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Restore session dari SharedPreferences saat app start.
  Future<void> restoreSession() async {
    final token = await getToken();
    final user = await getUser();
    if (token != null && token.isNotEmpty && user != null) {
      _api.setToken(token);
      userNotifier.value = user;
    } else {
      _api.clearToken();
      userNotifier.value = null;
    }
  }

  /// Login dengan email dan password. Mengembalikan [UserModel] dan token.
  ///
  /// Response backend yang diharapkan:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Login berhasil",
  ///   "data": {
  ///     "user": { "id": 1, "name": "...", "email": "...", "role": "customer" },
  ///     "token": "eyJ..."
  ///   }
  /// }
  /// ```
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      ApiConfig.loginEndpoint,
      body: {'email': email, 'password': password},
    );

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Respons login tidak valid dari server.');
    }

    final userJson = data['user'];
    final token = data['token'];

    if (userJson == null || userJson is! Map) {
      throw ApiException('Data user tidak ditemukan dalam respons login.');
    }
    if (token == null || token is! String || token.isEmpty) {
      throw ApiException('Token tidak ditemukan dalam respons login.');
    }

    final user = UserModel.fromJson(userJson as Map<String, dynamic>);
    await _saveSession(token, user);
    _api.setToken(token);
    userNotifier.value = user;

    return user;
  }

  /// Registrasi akun customer baru. Mengembalikan [UserModel].
  ///
  /// Token dan data user disimpan ke [SharedPreferences] dan
  /// [userNotifier] diperbarui.
  ///
  /// Response backend yang diharapkan:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Registrasi berhasil",
  ///   "data": {
  ///     "user": { "id": 1, "name": "...", "email": "...", "role": "customer" },
  ///     "token": "eyJ..."
  ///   }
  /// }
  /// ```
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String? address,
  }) async {
    final response = await _api.post(
      ApiConfig.registerEndpoint,
      body: {
        'name': name,
        'email': email,
        'password': password,
        if (address != null && address.isNotEmpty) 'address': address,
      },
    );

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Respons registrasi tidak valid dari server.');
    }

    final userJson = data['user'];
    final token = data['token'];

    if (userJson == null || userJson is! Map) {
      throw ApiException('Data user tidak ditemukan dalam respons registrasi.');
    }
    if (token == null || token is! String || token.isEmpty) {
      throw ApiException('Token tidak ditemukan dalam respons registrasi.');
    }

    final user = UserModel.fromJson(userJson as Map<String, dynamic>);
    await _saveSession(token, user);
    _api.setToken(token);
    userNotifier.value = user;

    return user;
  }

  /// Mengambil profil pengguna yang sedang login menggunakan token yang tersimpan.
  Future<UserModel> me() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      throw ApiException('Belum login. Silakan login terlebih dahulu.');
    }

    _api.setToken(token);
    final response = await _api.get('/auth/me');

    final data = response['data'];
    if (data == null || data is! Map) {
      throw ApiException('Data profil tidak ditemukan dalam respons server.');
    }

    final user = UserModel.fromJson(data as Map<String, dynamic>);
    await _saveSession(token, user);
    userNotifier.value = user;
    return user;
  }

  /// Logout: hapus token dan data user dari penyimpanan, reset API client.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    _api.clearToken();
    userNotifier.value = null;
  }

  Future<void> _saveSession(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }
}
