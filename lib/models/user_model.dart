import 'package:canteengomain/core/constants/app_constants.dart';

/// User model representing a CanteenGo user
class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String role;
  final String? profileImage;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    required this.role,
    this.profileImage,
    this.createdAt,
  });

  /// Create UserModel from JSON response
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final createdAt = json['created_at'];
    return UserModel(
      id: rawId is num ? rawId.toInt() : int.tryParse('$rawId') ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString(),
      role: json['role']?.toString() ?? 'student',
      profileImage: json['profile_image']?.toString(),
      createdAt: createdAt is String ? DateTime.tryParse(createdAt) : null,
    );
  }

  /// Convert UserModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'role': role,
      'profile_image': profileImage,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Check if user is staff or admin
  bool get isStaff => role == AppConstants.roleStaff || role == AppConstants.roleAdmin;

  /// Check if user is admin
  bool get isAdmin => role == AppConstants.roleAdmin;

  @override
  String toString() {
    return 'UserModel(id: $id, fullName: $fullName, email: $email, role: $role)';
  }
}
