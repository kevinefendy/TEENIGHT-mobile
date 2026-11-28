import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  static String get baseUrl {
    if (kIsWeb) {
      return _baseUrl;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/v1';
    }

    return _baseUrl;
  }

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
}
