import 'package:canteengomain/models/user_model.dart';

/// Authentication response model
class AuthResponse {
  final bool success;
  final String? accessToken;
  final String? refreshToken;
  final UserModel? user;
  final String? message;
  final Map<String, dynamic>? errors;

  AuthResponse({
    required this.success,
    this.accessToken,
    this.refreshToken,
    this.user,
    this.message,
    this.errors,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] as bool? ?? false,
      accessToken: json['access'] as String? ?? json['access_token'] as String?,
      refreshToken: json['refresh'] as String? ?? json['refresh_token'] as String?,
      user: json['user'] != null
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String?,
      errors: json['errors'] != null ? Map<String, dynamic>.from(json['errors']) : null,
    );
  }
}
