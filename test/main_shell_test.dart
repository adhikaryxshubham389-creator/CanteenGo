import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/screens/home/home_screen.dart';
import 'package:canteengomain/screens/main_shell.dart';
import 'package:canteengomain/screens/menu/menu_screen.dart';
import 'package:canteengomain/screens/orders/order_history_screen.dart';
import 'package:canteengomain/screens/profile/profile_screen.dart';

void main() {
  testWidgets('bottom navigation switches between all four tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => FoodProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const MaterialApp(home: MainShell()),
      ),
    );
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.restaurant_menu_outlined));
    await tester.pump();
    expect(find.byType(MenuScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pump();
    expect(find.byType(OrderHistoryScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pump();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
