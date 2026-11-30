import 'package:flutter/foundation.dart';

/// Konfigurasi API global (dipakai oleh lib/services/* yang lama).
class ApiConfig {
  ApiConfig._();

  static const String baseUrlOverride = '';

  // Path endpoint (sesuaikan dengan backend kamu)
  static const String loginEndpoint = '/auth/login'; 
  static const String registerEndpoint = '/auth/register';

  static String get baseUrl {
    if (baseUrlOverride.isNotEmpty) return baseUrlOverride;

    if (kIsWeb) {
      return 'http://localhost:3000/api/v1';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api/v1';
    }

    return 'http://localhost:3000/api/v1';
  }
}
