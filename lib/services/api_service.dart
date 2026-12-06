
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:canteengomain/core/config/api_config.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Central API service for all HTTP requests to the Django backend.
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  final _storage = const FlutterSecureStorage();

  // Shared in-flight refresh so several simultaneous 401s cannot race the
  // rotating refresh token (the backend blacklists the old one).
  Future<bool>? _refreshInFlight;

  // Get the access token from secure storage.
  Future<String?> get accessToken async =>
      await _storage.read(key: AppConstants.tokenKey);

  // Get the refresh token from secure storage.
  Future<String?> get refreshToken async =>
      await _storage.read(key: AppConstants.refreshTokenKey);

  // Store tokens in secure storage.
  Future<void> storeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(
      key: AppConstants.tokenKey,
      value: accessToken,
    );
    await _storage.write(
      key: AppConstants.refreshTokenKey,
      value: refreshToken,
    );
  }

  // Clear tokens from secure storage.
  Future<void> clearTokens() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
  }

  // Build headers with authorization token.
  Future<Map<String, String>> _getHeaders({
    bool requireAuth = false,
  }) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requireAuth) {
      final token = await accessToken;
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Handle HTTP responses and decode JSON lists and objects.
  static dynamic _handleResponse(http.Response response) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }

    final Map<String, dynamic>? body =
        decoded is Map<String, dynamic> ? decoded : null;

    switch (response.statusCode) {
      case 200:
      case 201:
      case 202:
        return decoded ?? response.body;

      case 400:
      case 401:
      case 403:
      case 404:
      case 500:
        throw ApiException(
          message: body?['message'] ?? body?['detail'] ?? 'Request failed',
          statusCode: response.statusCode,
          errors: body?['errors'] ?? body,
        );

      default:
        throw ApiException(
          message: 'Unexpected error occurred',
          statusCode: response.statusCode,
          errors: body,
        );
    }
  }

  /// Attempt to refresh the access token once. Concurrent callers share the
  /// same future so the rotating refresh token is only used once.
  Future<bool> _tryRefreshToken() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<bool> _performRefresh() async {
    final currentRefresh = await refreshToken;
    if (currentRefresh == null) return false;

    try {
      // Called directly (not through [post]) to avoid a refresh loop.
      final response = await http.post(
        Uri.parse('${ApiConfig.apiBase}${AppConstants.authTokenRefresh}'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'refresh': currentRefresh}),
      ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds));

      if (response.statusCode != 200) return false;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return false;
      final newAccess = decoded['access'];
      if (newAccess is! String || newAccess.isEmpty) return false;

      final rotated = decoded['refresh'];
      await storeTokens(
        accessToken: newAccess,
        refreshToken: rotated is String && rotated.isNotEmpty
            ? rotated
            : currentRefresh,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Send a request and retry once with a refreshed token after a 401.
  Future<http.Response> _sendWithAuthRetry({
    required Future<http.Response> Function(Map<String, String> headers) send,
    required bool requireAuth,
    bool allowRetry = true,
  }) async {
    final headers = await _getHeaders(requireAuth: requireAuth);
    final response = await send(headers);

    if (requireAuth && response.statusCode == 401 && allowRetry) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        return _sendWithAuthRetry(
          send: send,
          requireAuth: requireAuth,
          allowRetry: false,
        );
      }
    }

    return response;
  }

  Future<dynamic> _run(Future<dynamic> Function() request) async {
    try {
      return await request();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: $e');
    }
  }

  // GET request.
  Future<dynamic> get(
      String endpoint, {
        bool requireAuth = false,
      }) {
    final uri = Uri.parse('${ApiConfig.apiBase}$endpoint');

    return _run(() async {
      final response = await _sendWithAuthRetry(
        requireAuth: requireAuth,
        send: (headers) => http.get(uri, headers: headers).timeout(
          const Duration(seconds: ApiConfig.timeoutSeconds),
        ),
      );
      return _handleResponse(response);
    });
  }

  // POST request.
  Future<dynamic> post(
      String endpoint, {
        Map<String, dynamic>? body,
        bool requireAuth = false,
      }) {
    final uri = Uri.parse('${ApiConfig.apiBase}$endpoint');

    return _run(() async {
      final response = await _sendWithAuthRetry(
        requireAuth: requireAuth,
        send: (headers) => http.post(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds)),
      );
      return _handleResponse(response);
    });
  }

  // PATCH request.
  Future<dynamic> patch(
      String endpoint, {
        Map<String, dynamic>? body,
        bool requireAuth = false,
      }) {
    final uri = Uri.parse('${ApiConfig.apiBase}$endpoint');

    return _run(() async {
      final response = await _sendWithAuthRetry(
        requireAuth: requireAuth,
        send: (headers) => http.patch(
          uri,
          headers: headers,
          body: jsonEncode(body),
        ).timeout(const Duration(seconds: ApiConfig.timeoutSeconds)),
      );
      return _handleResponse(response);
    });
  }

  // DELETE request.
  Future<dynamic> delete(
      String endpoint, {
        bool requireAuth = false,
      }) {
    final uri = Uri.parse('${ApiConfig.apiBase}$endpoint');

    return _run(() async {
      final response = await _sendWithAuthRetry(
        requireAuth: requireAuth,
        send: (headers) => http.delete(uri, headers: headers).timeout(
          const Duration(seconds: ApiConfig.timeoutSeconds),
        ),
      );
      if (response.statusCode == 204) {
        return null;
      }
      return _handleResponse(response);
    });
  }
}

// Custom exception for API errors.
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final dynamic errors;

  ApiException({
    required this.message,
    this.statusCode = 500,
    this.errors,
  });

  @override
  String toString() {
    final errorDetails =
    errors != null ? ' | Details: $errors' : '';

    return 'ApiException: $message$errorDetails (Status: $statusCode)';
  }
}
