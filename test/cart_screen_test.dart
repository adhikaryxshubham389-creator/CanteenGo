import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/screens/cart/cart_screen.dart';

FoodModel food(int id, {String name = 'Veg Momo', double price = 100}) {
  return FoodModel(
    id: id,
    name: name,
    description: 'Steamed dumplings',
    price: price,
    categoryId: 1,
    categoryName: 'Momo',
    isAvailable: true,
  );
}

void main() {
  testWidgets('cart screen renders items and updates quantities', (
    tester,
  ) async {
    final cart = CartProvider()..addItem(food(1), quantity: 2);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>.value(value: cart),
          ChangeNotifierProvider<OrderProvider>(
            create: (_) => OrderProvider(),
          ),
        ],
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Veg Momo'), findsOneWidget);
    expect(find.text('Rs. 200'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(cart.items.first.quantity, 3);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(cart.items.first.quantity, 2);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    expect(cart.isEmpty, isTrue);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('empty cart shows a continue-shopping action', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>(
            create: (_) => CartProvider(),
          ),
          ChangeNotifierProvider<OrderProvider>(
            create: (_) => OrderProvider(),
          ),
        ],
        child: const MaterialApp(home: CartScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);
  });
}
