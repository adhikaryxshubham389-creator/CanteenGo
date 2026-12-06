import 'package:flutter/foundation.dart';
import 'package:canteengomain/models/cart_item_model.dart';
import 'package:canteengomain/models/food_model.dart';

/// Shopping cart provider for managing cart items and calculations
class CartProvider extends ChangeNotifier {
  /// Upper bound per line item; mirrors the backend order-item validation.
  static const int maxQuantityPerItem = 99;

  final List<CartItemModel> _items = [];

  int _clampQuantity(int value) {
    if (value < 1) return 1;
    if (value > maxQuantityPerItem) return maxQuantityPerItem;
    return value;
  }

  List<CartItemModel> get items => List.unmodifiable(_items);

  /// Get number of items in cart (unique items)
  int get itemCount => _items.length;

  /// Get total quantity of all items
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Get cart subtotal
  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  /// Check if cart is empty
  bool get isEmpty => _items.isEmpty;

  /// Check if cart has items
  bool get isNotEmpty => _items.isNotEmpty;

  /// Add food item to cart
  void addItem(FoodModel food, {int quantity = 1}) {
    if (!food.isAvailable || quantity < 1) {
      return;
    }

    final existingIndex = _items.indexWhere(
      (item) => item.food.id == food.id,
    );

    if (existingIndex >= 0) {
      // Item already in cart, increase quantity (bounded).
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _clampQuantity(
          _items[existingIndex].quantity + quantity,
        ),
      );
    } else {
      // New item
      _items.add(CartItemModel(
        food: food,
        quantity: _clampQuantity(quantity),
      ));
    }

    notifyListeners();
  }

  /// Remove item from cart
  void removeItem(int foodId) {
    _items.removeWhere((item) => item.food.id == foodId);
    notifyListeners();
  }

  /// Increase quantity of an item
  void increaseQuantity(int foodId) {
    final index = _items.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _clampQuantity(_items[index].quantity + 1),
      );
      notifyListeners();
    }
  }

  /// Decrease quantity of an item
  void decreaseQuantity(int foodId) {
    final index = _items.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity - 1,
        );
      } else {
        removeItem(foodId);
      }
      notifyListeners();
    }
  }

  /// Set quantity of an item
  void setQuantity(int foodId, int quantity) {
    if (quantity < 1) {
      removeItem(foodId);
      return;
    }

    final index = _items.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _clampQuantity(quantity),
      );
      notifyListeners();
    }
  }

  /// Clear all items from cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Check if a food item is in cart
  bool isInCart(int foodId) {
    return _items.any((item) => item.food.id == foodId);
  }

  /// Get quantity of a specific food item in cart (0 when absent).
  int getQuantity(int foodId) {
    for (final item in _items) {
      if (item.food.id == foodId) return item.quantity;
    }
    return 0;
  }
}
