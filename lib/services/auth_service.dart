
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  // LOGIN
  static Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      ApiConfig.loginEndpoint,
      body: {
        'email': email,
        'password': password,
      },
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Login failed.',
      );
    }

    final data = response['data'];
    final token = data['token'];
    final user = UserModel.fromJson(data['user']);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
    await prefs.setString(
      _userKey,
      jsonEncode(user.toJson()),
    );

    return user;
  }

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      ApiConfig.registerEndpoint,
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Registration failed.',
      );
    }

    return response;
  }

  // GET SAVED TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // GET SAVED USER
  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();

    final userData = prefs.getString(_userKey);

    if (userData == null) {
      return null;
    }

    return UserModel.fromJson(
      jsonDecode(userData),
    );
  }

  // CHECK LOGIN STATUS
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
