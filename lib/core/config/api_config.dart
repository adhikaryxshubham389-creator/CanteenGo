import 'package:canteengomain/core/constants/app_constants.dart';

/// API configuration for connecting Flutter to Django backend
class ApiConfig {
  ApiConfig._();

  /// Base URL for the Django API
  /// On Android emulator, use http://10.0.2.2:8000 to reach localhost on host
  /// On physical device, use your computer's local IP address
  static String get baseUrl => AppConstants.baseUrl;

  /// Full API base path (no /api prefix — endpoints already include it)
  static String get apiBase => baseUrl;

  /// Default timeout in seconds
  static const int timeoutSeconds = 30;
}
