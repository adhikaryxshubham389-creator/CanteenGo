import 'package:flutter_test/flutter_test.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/providers/cart_provider.dart';

FoodModel food(
  int id, {
  String name = 'Veg Momo',
  double price = 100,
  bool available = true,
}) {
  return FoodModel(
    id: id,
    name: name,
    description: 'Test food',
    price: price,
    categoryId: 1,
    categoryName: 'Momo',
    isAvailable: available,
  );
}

void main() {
  group('CartProvider', () {
    test('starts empty', () {
      final cart = CartProvider();
      expect(cart.isEmpty, isTrue);
      expect(cart.totalQuantity, 0);
      expect(cart.subtotal, 0);
    });

    test('adds an item and merges the same food', () {
      final cart = CartProvider();
      cart.addItem(food(1), quantity: 2);
      cart.addItem(food(1), quantity: 3);

      expect(cart.items.length, 1);
      expect(cart.items.first.quantity, 5);
      expect(cart.totalQuantity, 5);
      expect(cart.subtotal, 500);
    });

    test('keeps different foods as separate lines', () {
      final cart = CartProvider();
      cart.addItem(food(1, price: 100));
      cart.addItem(food(2, name: 'Samosa', price: 30));

      expect(cart.items.length, 2);
      expect(cart.subtotal, 130);
    });

    test('ignores unavailable food and non-positive quantity', () {
      final cart = CartProvider();
      cart.addItem(food(1, available: false));
      cart.addItem(food(2), quantity: 0);

      expect(cart.isEmpty, isTrue);
    });

    test('never exceeds the maximum quantity per item', () {
      final cart = CartProvider();
      cart.addItem(food(1), quantity: 500);
      expect(cart.items.first.quantity, CartProvider.maxQuantityPerItem);

      cart.increaseQuantity(1);
      expect(cart.items.first.quantity, CartProvider.maxQuantityPerItem);

      cart.setQuantity(1, 1000);
      expect(cart.items.first.quantity, CartProvider.maxQuantityPerItem);
    });

    test('decreasing quantity removes the item at one', () {
      final cart = CartProvider();
      cart.addItem(food(1), quantity: 2);

      cart.decreaseQuantity(1);
      expect(cart.items.first.quantity, 1);

      cart.decreaseQuantity(1);
      expect(cart.isEmpty, isTrue);
    });

    test('setQuantity below one removes the item', () {
      final cart = CartProvider();
      cart.addItem(food(1));
      cart.setQuantity(1, 0);
      expect(cart.isEmpty, isTrue);
    });

    test('getQuantity is safe for absent items', () {
      final cart = CartProvider();
      expect(cart.getQuantity(99), 0);
      cart.addItem(food(1), quantity: 4);
      expect(cart.getQuantity(1), 4);
    });

    test('removeItem only removes the requested food', () {
      final cart = CartProvider();
      cart.addItem(food(1));
      cart.addItem(food(2));
      cart.removeItem(1);

      expect(cart.items.length, 1);
      expect(cart.items.first.food.id, 2);
    });

    test('clearCart removes everything', () {
      final cart = CartProvider();
      cart.addItem(food(1));
      cart.addItem(food(2));
      cart.clearCart();

      expect(cart.isEmpty, isTrue);
      expect(cart.subtotal, 0);
    });

    test('notifies listeners on changes', () {
      final cart = CartProvider();
      var notifications = 0;
      cart.addListener(() => notifications++);

      cart.addItem(food(1));
      cart.increaseQuantity(1);
      cart.decreaseQuantity(1);
      cart.removeItem(1);

      expect(notifications, greaterThanOrEqualTo(4));
    });
  });
}
