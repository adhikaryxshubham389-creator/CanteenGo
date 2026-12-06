import 'package:flutter/foundation.dart';
import 'package:canteengomain/models/category_model.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/services/food_service.dart';

/// Food provider for managing menu data
class FoodProvider extends ChangeNotifier {
  final FoodService _foodService = FoodService.instance;

  List<CategoryModel> _categories = [];
  List<FoodModel> _foods = [];
  List<FoodModel> _filteredFoods = [];
  CategoryModel? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  List<FoodModel> get foods => _foods;
  List<FoodModel> get filteredFoods => _filteredFoods;
  CategoryModel? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get foods by category
  List<FoodModel> getFoodsByCategory(int categoryId) {
    return _foods.where((food) => food.categoryId == categoryId).toList();
  }

  /// Get available foods
  List<FoodModel> get availableFoods {
    return _foods.where((food) => food.isAvailable).toList();
  }

  /// Load categories and foods from the backend.
  ///
  /// Called when a menu screen is opened so staff changes are picked up.
  Future<void> initialize() async {
    await loadCategories();
    await loadFoods();
  }

  /// Reload the menu from the backend (used by retry/refresh actions).
  Future<void> refresh() => initialize();

  /// Load all categories
  Future<void> loadCategories() async {
    _setLoading(true);
    _setError(null);

    try {
      _categories = await _foodService.getCategories();
      _setLoading(false);
    } catch (e) {
      _setError(
        e is ApiException ? e.message : 'Failed to load categories',
      );
      _setLoading(false);
    }
  }

  /// Load all foods
  Future<void> loadFoods({int? categoryId, String? search}) async {
    _setLoading(true);
    _setError(null);

    try {
      _foods = await _foodService.getFoods(
        categoryId: categoryId,
        search: search,
      );
      _applyFilters();
      _setLoading(false);
    } catch (e) {
      _setError(e is ApiException ? e.message : 'Failed to load foods');
      _setLoading(false);
    }
  }

  /// Select a category filter
  void selectCategory(CategoryModel? category) {
    _selectedCategory = category;
    if (category == null) {
      _filteredFoods = _foods;
    } else {
      _filteredFoods = getFoodsByCategory(category.id);
    }
    notifyListeners();
  }

  /// Search foods by keyword within the selected category (if any).
  void searchFoods(String query) {
    final base = _selectedCategory == null
        ? _foods
        : getFoodsByCategory(_selectedCategory!.id);
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      _filteredFoods = base;
    } else {
      final lower = trimmed.toLowerCase();
      _filteredFoods = base.where((food) {
        return food.name.toLowerCase().contains(lower) ||
            food.description.toLowerCase().contains(lower);
      }).toList();
    }
    notifyListeners();
  }

  /// Clear search and category filters
  void clearFilters() {
    _selectedCategory = null;
    _filteredFoods = _foods;
    notifyListeners();
  }

  void _applyFilters() {
    if (_selectedCategory != null) {
      _filteredFoods = getFoodsByCategory(_selectedCategory!.id);
    } else {
      _filteredFoods = _foods;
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

  /// Create a new food item (staff/admin only)
  Future<FoodModel> createFood({
    required String name,
    required String description,
    required double price,
    required int categoryId,
    String? image,
    bool isAvailable = true,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final food = await _foodService.createFood(
        name: name,
        description: description,
        price: price,
        categoryId: categoryId,
        image: image,
        isAvailable: isAvailable,
      );
      _foods.add(food);
      _applyFilters();
      _setLoading(false);
      return food;
    } catch (e) {
      _setError('Failed to create food item');
      _setLoading(false);
      rethrow;
    }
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
    _setLoading(true);
    _setError(null);
    try {
      final food = await _foodService.updateFood(
        foodId: foodId,
        name: name,
        description: description,
        price: price,
        image: image,
        categoryId: categoryId,
        isAvailable: isAvailable,
      );
      final index = _foods.indexWhere((f) => f.id == foodId);
      if (index >= 0) {
        _foods[index] = food;
      }
      _applyFilters();
      _setLoading(false);
      return food;
    } catch (e) {
      _setError('Failed to update food item');
      _setLoading(false);
      rethrow;
    }
  }

  /// Delete a food item (staff/admin only)
  Future<void> deleteFood(int foodId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _foodService.deleteFood(foodId);
      _foods.removeWhere((food) => food.id == foodId);
      _applyFilters();
      _setLoading(false);
    } catch (e) {
      _setError(e is ApiException ? e.message : 'Failed to delete food item');
      _setLoading(false);
      rethrow;
    }
  }
}
