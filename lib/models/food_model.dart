import 'package:canteengomain/core/constants/app_constants.dart';

/// Food item model
class FoodModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String? image;
  final int categoryId;
  final String categoryName;
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FoodModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.image,
    required this.categoryId,
    required this.categoryName,
    required this.isAvailable,
    this.createdAt,
    this.updatedAt,
  });

  /// Create FoodModel from JSON.
  ///
  /// Every field is parsed defensively: missing keys, explicit `null`s and
  /// values of an unexpected type fall back to safe defaults instead of
  /// throwing a `_TypeError`. This keeps a single malformed record from
  /// crashing the app. The Django REST Framework backend serializes `price`
  /// as a string (e.g. `"100.00"`), `image`/`image_url` as `null` when no
  /// image is set, and `category` as the numeric category id; all of these
  /// shapes are handled.
  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: _toInt(json['id']) ?? 0,
      name: _toStringOrNull(json['name']) ?? '',
      description: _toStringOrNull(json['description']) ?? '',
      price: _toDouble(json['price']) ?? 0.0,
      image: _resolveImageUrl(
        _nonEmptyString(json['image_url']) ?? _nonEmptyString(json['image']),
      ),
      categoryId: _toInt(json['category']) ?? _toInt(json['category_id']) ?? 0,
      categoryName: _toStringOrNull(json['category_name']) ?? '',
      isAvailable: _toBool(json['is_available']) ?? true,
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  /// Safely build a [FoodModel] from an arbitrary value, such as navigation
  /// route arguments.
  ///
  /// Returns `null` when [value] is `null`, when it is neither a [FoodModel]
  /// nor a JSON-like map, or when it cannot be converted into a valid
  /// [FoodModel]. Callers can then handle the absence gracefully instead of
  /// crashing with `type 'Null' is not a subtype of type 'FoodModel'`.
  static FoodModel? tryParse(Object? value) {
    if (value == null) return null;
    if (value is FoodModel) return value;
    if (value is Map) {
      try {
        return FoodModel.fromJson(Map<String, dynamic>.from(value));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      final asInt = int.tryParse(trimmed);
      if (asInt != null) return asInt;
      final asDouble = double.tryParse(trimmed);
      if (asDouble != null) return asDouble.toInt();
    }
    return null;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return double.tryParse(trimmed);
    }
    return null;
  }

  static bool? _toBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return null;
  }

  static String? _toStringOrNull(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    return null;
  }

  static String? _nonEmptyString(dynamic value) {
    final string = _toStringOrNull(value)?.trim();
    if (string == null || string.isEmpty) return null;
    return string;
  }

  static String? _resolveImageUrl(String? value) {
    if (value == null) return null;

    final uri = Uri.tryParse(value);
    if (uri == null) return null;

    // Absolute image URLs (including URLs served by a separate media host)
    // must not be rewritten to point at the Flutter app's own origin.
    if (uri.hasScheme) return value;

    final baseUri = Uri.tryParse(AppConstants.baseUrl);
    if (baseUri == null) return value;
    return baseUri.resolveUri(uri).toString();
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return DateTime.tryParse(trimmed);
    }
    return null;
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'category': categoryId,
      'category_name': categoryName,
      'is_available': isAvailable,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  FoodModel copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? image,
    int? categoryId,
    String? categoryName,
    bool? isAvailable,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'FoodModel(id: $id, name: $name, price: $price, available: $isAvailable)';
  }
}
