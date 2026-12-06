// Regression test for:
//   type 'Null' is not a subtype of type 'FoodModel' in type cast
//
// Verifies that navigating to the food details route with a FoodModel as
// route arguments forwards those arguments through the app's route generator
// and builds the details screen without throwing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canteengomain/main.dart';
import 'package:canteengomain/models/food_model.dart';
import 'package:canteengomain/navigation/app_routes.dart';
import 'package:canteengomain/screens/food_details/food_details_screen.dart';
import 'package:canteengomain/screens/splash/splash_screen.dart';

void main() {
  final testFood = FoodModel(
    id: 1,
    name: 'Veg Momo',
    description: 'Steamed vegetable dumplings served with spicy sauce',
    price: 100.0,
    image: null,
    categoryId: 1,
    categoryName: 'Momo',
    isAvailable: true,
  );

  testWidgets(
    'navigating to foodDetails with a FoodModel argument does not throw '
    '"type Null is not a subtype of type FoodModel in type cast"',
    (WidgetTester tester) async {
      SplashScreen.skipAutoNavigation = true;

      await tester.pumpWidget(const CanteenGoApp());
      await tester.pump();

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRoutes.foodDetails, arguments: testFood);

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // No exception should have been raised while building the route.
      expect(tester.takeException(), isNull);

      // The details screen should be shown with the passed-in food.
      expect(find.byType(FoodDetailsScreen), findsOneWidget);
      expect(find.text('Veg Momo'), findsWidgets);

      SplashScreen.skipAutoNavigation = false;
    },
  );
}
