import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

/// Базовый URL API (Docker: `docker compose up` → порт 8080 на хосте).
///
/// Переопределение: `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080`
class ApiConfig {
  static const int port = 8080;

  /// Если `true`, используется [phoneHost] (телефон в той же Wi‑Fi сети, что и ПК).
  static const bool usePhoneLan =
      bool.fromEnvironment('USE_PHONE_LAN', defaultValue: false);

  static const String phoneHost = '192.168.1.25';

  static String get _defaultHost {
    if (kIsWeb) return '127.0.0.1';
    if (Platform.isAndroid) return '10.0.2.2';
    return '127.0.0.1';
  }

  static String get apiBaseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (fromEnv.isNotEmpty) {
      return fromEnv.endsWith('/') ? fromEnv.substring(0, fromEnv.length - 1) : fromEnv;
    }
    if (usePhoneLan) {
      return 'http://$phoneHost:$port';
    }
    return 'http://$_defaultHost:$port';
  }
}
