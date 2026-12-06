import 'package:canteengomain/models/food_model.dart';

/// Cart item model - represents a food item in the shopping cart
class CartItemModel {
  final FoodModel food;
  int quantity;

  CartItemModel({
    required this.food,
    this.quantity = 1,
  });

  /// Calculate subtotal for this cart item
  double get subtotal => food.price * quantity;

  /// Create a copy with updated quantity
  CartItemModel copyWith({FoodModel? food, int? quantity}) {
    return CartItemModel(
      food: food ?? this.food,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItemModel && other.food.id == food.id;
  }

  @override
  int get hashCode => food.id.hashCode;

  @override
  String toString() {
    return 'CartItemModel(food: ${food.name}, qty: $quantity, subtotal: $subtotal)';
  }
}
