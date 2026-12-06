// Regression tests for screens that previously used a hard `as OrderModel`
// cast on route arguments. Opening such a route without arguments must show a
// friendly message instead of crashing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canteengomain/main.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/navigation/app_routes.dart';
import 'package:canteengomain/screens/checkout/order_confirmation_screen.dart';
import 'package:canteengomain/screens/orders/order_tracking_screen.dart';
import 'package:canteengomain/screens/splash/splash_screen.dart';

void main() {
  setUp(() {
    SplashScreen.skipAutoNavigation = true;
  });

  testWidgets('order tracking without arguments does not crash', (
    tester,
  ) async {
    await tester.pumpWidget(const CanteenGoApp());
    await tester.pump();

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.orderTracking);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(OrderTrackingScreen), findsOneWidget);
    expect(find.text('This order could not be loaded.'), findsOneWidget);
  });

  testWidgets('order confirmation without arguments does not crash', (
    tester,
  ) async {
    await tester.pumpWidget(const CanteenGoApp());
    await tester.pump();

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.orderConfirmation);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.byType(OrderConfirmationScreen), findsOneWidget);
    expect(find.text('Order details are not available.'), findsOneWidget);
  });

  testWidgets('order confirmation shows the real token number', (
    tester,
  ) async {
    final order = OrderModel(
      id: 2,
      orderNumber: 'CG-0002',
      customerId: 3,
      customerName: 'Customer User',
      totalAmount: 120,
      status: 'PREPARING',
      fulfilmentType: 'CAMPUS_DELIVERY',
      deliveryLocation: 'Block A, Room 204',
      paymentMethod: 'CASH',
      paymentStatus: 'PENDING',
      items: [
        OrderItemModel(
          id: 3,
          orderId: 2,
          foodId: 11,
          foodName: 'Dal Bhat',
          quantity: 1,
          price: 120,
          subtotal: 120,
        ),
      ],
    );

    await tester.pumpWidget(const CanteenGoApp());
    await tester.pump();

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.orderConfirmation, arguments: order);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
    expect(find.text('TOKEN NUMBER'), findsOneWidget);
    expect(find.text('CG-0002'), findsOneWidget);
    expect(find.text('Campus delivery'), findsOneWidget);
    expect(find.text('Dal Bhat'), findsOneWidget);
  });
}
