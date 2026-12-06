import 'package:flutter/foundation.dart';
import 'package:canteengomain/models/user_model.dart';
import 'package:canteengomain/services/auth_service.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

/// Authentication provider for managing user auth state
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;

  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitialized = false;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get registrationErrors => _registrationErrors;
  bool get isInitialized => _isInitialized;
  bool get isStaff => _user?.isStaff ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;

  Map<String, dynamic>? _registrationErrors;

  static String _describeError(Object error) =>
      error is ApiException ? error.message : error.toString();

  /// Initialize auth state - check if user is already logged in
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _setLoading(true);
    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        final user = await _authService.getProfile();
        if (user != null) {
          _user = user;
          _isAuthenticated = true;
          await _authService.storeUser(user);
        } else {
          await _authService.logout();
        }
      }
    } catch (e) {
      if (e is ApiException && e.statusCode == 401) {
        await _authService.logout();
      }
      _setError('Failed to initialize authentication');
    } finally {
      _setLoading(false);
    }
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        _user = response.user;
        _isAuthenticated = true;
        await _authService.storeUser(response.user!);
        _setLoading(false);
        return true;
      } else {
        _setError(response.message ?? 'Login failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_describeError(e));
      _setLoading(false);
      return false;
    }
  }

  /// Register user
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    String? phoneNumber,
    String role = AppConstants.roleStudent,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        phoneNumber: phoneNumber,
        role: role,
      );

      if (response.success) {
        _registrationErrors = null;
        _setLoading(false);
        return true;
      } else {
        _registrationErrors = response.errors;
        _setError(response.message ?? 'Registration failed');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        _registrationErrors = e.errors is Map
            ? Map<String, dynamic>.from(e.errors as Map)
            : null;
        _setError(e.message);
      } else {
        _registrationErrors = null;
        _setError(e.toString());
      }
      _setLoading(false);
      return false;
    }
  }

  /// Change password for the authenticated user.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_describeError(e));
      _setLoading(false);
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _isAuthenticated = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String fullName,
    required String email,
    String? phoneNumber,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedUser = await _authService.updateProfile(
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
      );

      if (updatedUser != null) {
        _user = updatedUser;
        _isAuthenticated = true;
        await _authService.storeUser(updatedUser);
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError('Failed to update profile');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(_describeError(e));
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
