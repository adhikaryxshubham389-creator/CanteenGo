import 'dart:convert';

import 'package:canteengomain/models/auth_response.dart';
import 'package:canteengomain/models/user_model.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Authentication service for handling user login, registration, and profile
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiService _api = ApiService.instance;

  /// Register a new user
  Future<AuthResponse> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    String? phoneNumber,
    String role = AppConstants.roleStudent,
  }) async {
    final response = await _api.post(
      AppConstants.authRegister,
      body: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
        'phone_number': phoneNumber,
        'role': role,
      },
    );

    return AuthResponse(
      success: true,
      accessToken: response['access'] as String?,
      refreshToken: response['refresh'] as String?,
      user: response['user'] != null
          ? UserModel.fromJson(response['user'] as Map<String, dynamic>)
          : null,
      message: response['message'] as String?,
      errors: response['errors'] != null
          ? Map<String, dynamic>.from(response['errors'])
          : null,
    );
  }

  /// Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      AppConstants.authLogin,
      body: {
        'email': email,
        'password': password,
      },
    );

    // Store tokens
    if (response['access'] != null && response['refresh'] != null) {
      await _api.storeTokens(
        accessToken: response['access'] as String,
        refreshToken: response['refresh'] as String,
      );

      // Save login session flag
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
    }

    return AuthResponse(
      success: true,
      accessToken: response['access'] as String?,
      refreshToken: response['refresh'] as String?,
      user: response['user'] != null
          ? UserModel.fromJson(response['user'] as Map<String, dynamic>)
          : null,
      message: response['message'] as String?,
    );
  }

  /// Refresh access token using refresh token
  Future<bool> refreshToken() async {
    final refreshToken = await _api.refreshToken;
    if (refreshToken == null) return false;

    try {
      final response = await _api.post(
        AppConstants.authTokenRefresh,
        body: {
          'refresh': refreshToken,
        },
      );

      if (response['access'] != null) {
        // The backend rotates refresh tokens (and blacklists the old one), so
        // the newly issued refresh token must be stored when present.
        final rotatedRefresh = response['refresh'];
        await _api.storeTokens(
          accessToken: response['access'] as String,
          refreshToken: rotatedRefresh is String && rotatedRefresh.isNotEmpty
              ? rotatedRefresh
              : refreshToken,
        );
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Get user profile
  Future<UserModel?> getProfile() async {
    final response = await _api.get(
      AppConstants.authProfile,
      requireAuth: true,
    );
    final userJson = response is Map<String, dynamic> ? response['user'] : null;
    if (userJson is! Map<String, dynamic>) {
      throw StateError('The profile API returned an invalid user response.');
    }
    return UserModel.fromJson(userJson);
  }

  /// Update user profile
  Future<UserModel?> updateProfile({
    required String fullName,
    required String email,
    String? phoneNumber,
  }) async {
    final response = await _api.patch(
      AppConstants.authProfileUpdate,
      body: {
        'full_name': fullName,
        'email': email,
        'phone_number': phoneNumber,
      },
      requireAuth: true,
    );
    final userJson = response is Map<String, dynamic> ? response['user'] : null;
    if (userJson is! Map<String, dynamic>) {
      throw StateError('The profile update API returned an invalid user response.');
    }
    return UserModel.fromJson(userJson);
  }

  /// Change the current user's password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _api.post(
      AppConstants.authChangePassword,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      },
      requireAuth: true,
    );
  }

  /// Logout user - revoke the refresh token (best effort) and clear the
  /// local session.
  Future<void> logout() async {
    final refreshToken = await _api.refreshToken;
    if (refreshToken != null) {
      try {
        await _api.post(
          AppConstants.authLogout,
          body: {'refresh': refreshToken},
          requireAuth: true,
        );
      } catch (_) {
        // The local session must still be cleared if the server is offline or
        // the token has already expired.
      }
    }
    await _api.clearTokens();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_logged_in');
    await prefs.remove(AppConstants.userKey);
  }

  /// Check if user is logged in (has token)
  Future<bool> isLoggedIn() async {
    final token = await _api.accessToken;
    return token != null;
  }

  /// Get stored user data
  Future<UserModel?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(AppConstants.userKey);
    if (userString != null) {
      return UserModel.fromJson(
        jsonDecode(userString) as Map<String, dynamic>,
      );
    }
    return null;
  }

  /// Store user data locally
  Future<void> storeUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
  }
}
