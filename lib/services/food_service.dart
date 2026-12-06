import 'package:canteengomain/models/category_model.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

export 'package:canteengomain/services/api_service.dart' show ApiException;

/// Food service for handling menu-related API calls
class FoodService {
  FoodService._();
  static final FoodService instance = FoodService._();

  final ApiService _api = ApiService.instance;

  /// Get all food categories
  Future<List<CategoryModel>> getCategories() async {
    final response = await _api.get(AppConstants.categories);
    // Null-safe: a null/invalid payload yields an empty list instead of
    // throwing; individual malformed entries are skipped.
    if (response == null) return const <CategoryModel>[];
    if (response is! List) {
      throw ApiException(
        message: 'Unexpected categories response from server.',
        errors: response,
      );
    }
    return response
        .whereType<Map<String, dynamic>>()
        .map(CategoryModel.fromJson)
        .toList();
  }

  /// Get all food items
  Future<List<FoodModel>> getFoods({int? categoryId, String? search}) async {
    final queryParams = <String, String>{};
    if (categoryId != null) {
      queryParams['category'] = categoryId.toString();
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    final queryString = queryParams.isNotEmpty
        ? '?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}'
        : '';

    final response = await _api.get('${AppConstants.foods}$queryString');
    return _parseFoodList(response);
  }

  /// Parse a food list response defensively.
  ///
  /// Returns an empty list for a `null` payload, supports DRF-style
  /// pagination (`{"results": [...]}`), throws [ApiException] on an
  /// unexpected (non-list) shape, and skips any `null`/malformed entries
  /// instead of crashing with a type cast error.
  List<FoodModel> _parseFoodList(dynamic response) {
    if (response == null) return const <FoodModel>[];
    if (response is Map) {
      // DRF pagination wrapper, just in case a backend paginates.
      final results = response['results'];
      if (results is List) return _parseFoodList(results);
      throw ApiException(
        message: 'Unexpected foods response from server.',
        errors: response,
      );
    }
    if (response is! List) {
      throw ApiException(
        message: 'Unexpected foods response from server.',
        errors: response,
      );
    }
    final foods = <FoodModel>[];
    for (final item in response) {
      if (item == null) continue; // skip null entries safely
      if (item is Map<String, dynamic>) {
        final food = FoodModel.tryParse(item);
        if (food != null) foods.add(food);
      }
    }
    return foods;
  }

  /// Get a single food item by ID
  Future<FoodModel> getFoodById(int foodId) async {
    final response = await _api.get('${AppConstants.foods}$foodId/');
    final food = FoodModel.tryParse(response);
    if (food == null) {
      // Surface a clear error instead of a `null`/cast crash; callers such as
      // FoodProvider/OrderHistory handle this without breaking.
      throw ApiException(
        message: 'Food item $foodId could not be loaded.',
        errors: response,
      );
    }
    return food;
  }

  /// Create a new food item (staff/admin only)
  Future<FoodModel> createFood({
    required String name,
    required String description,
    required double price,
    required int categoryId,
    String? image,
    bool isAvailable = true,
  }) async {
    final response = await _api.post(
      '${AppConstants.foods}create/',
      body: {
        'name': name,
        'description': description,
        'price': price,
        'category': categoryId,
        'image': image,
        'is_available': isAvailable,
      },
      requireAuth: true,
    );
    final foodJson = response is Map<String, dynamic> ? response['food'] : null;
    if (foodJson is! Map<String, dynamic>) {
      throw StateError('The food creation API returned an invalid response.');
    }
    return FoodModel.fromJson(foodJson);
  }

  /// Update a food item (staff/admin only)
  Future<FoodModel> updateFood({
    required int foodId,
    String? name,
    String? description,
    double? price,
    String? image,
    int? categoryId,
    bool? isAvailable,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (description != null) body['description'] = description;
    if (price != null) body['price'] = price;
    if (image != null) body['image'] = image;
    if (categoryId != null) body['category'] = categoryId;
    if (isAvailable != null) body['is_available'] = isAvailable;

    final response = await _api.patch(
      '${AppConstants.foods}$foodId/update/',
      body: body,
      requireAuth: true,
    );
    final foodJson = response is Map<String, dynamic> ? response['food'] : null;
    if (foodJson is! Map<String, dynamic>) {
      throw StateError('The food update API returned an invalid response.');
    }
    return FoodModel.fromJson(foodJson);
  }

  /// Delete a food item (staff/admin only)
  Future<void> deleteFood(int foodId) async {
    await _api.delete('${AppConstants.foods}$foodId/delete/', requireAuth: true);
  }
}
