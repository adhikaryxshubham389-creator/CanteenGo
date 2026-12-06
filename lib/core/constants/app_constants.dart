import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// CanteenGo application constants
class AppConstants {
  // App Info
  static const String appName = 'CanteenGo';
  static const String tagline = 'Skip the Queue. Enjoy Your Break.';

  // API Configuration
  // For Flutter Web (Chrome), use localhost
  // For Android emulator, use 10.0.2.2 to reach localhost on the host machine
  // For physical device, use your computer's local network IP (e.g., 192.168.1.x)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    // The Android emulator reaches the host machine through 10.0.2.2.
    // Desktop/iOS simulators can use localhost directly. A physical Android
    // phone needs the computer's LAN IP instead (see README).
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }
  static const String apiVersion = '/api';

  // API Endpoints
  static const String authRegister = '$apiVersion/auth/register/';
  static const String authLogin = '$apiVersion/auth/login/';
  static const String authTokenRefresh = '$apiVersion/auth/token/refresh/';
  static const String authProfile = '$apiVersion/auth/profile/';
  static const String authProfileUpdate = '$apiVersion/auth/profile/update/';
  static const String authChangePassword = '$apiVersion/auth/change-password/';
  static const String authLogout = '$apiVersion/auth/logout/';

  static const String categories = '$apiVersion/categories/';
  static const String foods = '$apiVersion/foods/';

  static const String orders = '$apiVersion/orders/';
  static const String staffOrders = '$apiVersion/staff/orders/';

  // Storage keys
  static const String tokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String isFirstLaunchKey = 'is_first_launch';

  // Currency
  static const String currencySymbol = 'Rs.';
  static const String currencyCode = 'NPR';

  // Pagination
  static const int defaultPageSize = 20;

  // Colors - CanteenGo Brand Palette
  static const Color primaryColor = Color(0xFFF47B35);      // Orange
  static const Color secondaryColor = Color(0xFF243247);    // Deep Navy
  static const Color backgroundColor = Color(0xFFFFF9F3);   // Light Cream
  static const Color surfaceColor = Color(0xFFFFFFFF);      // White
  static const Color textPrimaryColor = Color(0xFF252525);  // Dark Charcoal
  static const Color textSecondaryColor = Color(0xFF737373);
  static const Color successColor = Color(0xFF4CAF50);      // Green
  static const Color warningColor = Color(0xFFFF9800);      // Amber
  static const Color errorColor = Color(0xFFF44336);        // Red
  static const Color dividerColor = Color(0xFFE0E0E0);

  // Order Status Colors
  static Color getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
        return primaryColor;
      case 'PREPARING':
        return warningColor;
      case 'READY_FOR_PICKUP':
      case 'READY_FOR_DELIVERY':
        return successColor;
      case 'COLLECTED':
      case 'DELIVERED':
      case 'CANCELLED':
        return secondaryColor;
      default:
        return textSecondaryColor;
    }
  }

  // User Roles
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';
  static const String roleStaff = 'staff';
  static const String roleAdmin = 'admin';
}
