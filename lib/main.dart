import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/providers/cart_provider.dart';
import 'package:canteengomain/providers/food_provider.dart';
import 'package:canteengomain/providers/order_provider.dart';
import 'package:canteengomain/core/theme/app_theme.dart';
import 'package:canteengomain/navigation/app_routes.dart';
import 'package:canteengomain/screens/splash/splash_screen.dart';
import 'package:canteengomain/screens/auth/onboarding_screen.dart';
import 'package:canteengomain/screens/auth/login_screen.dart';
import 'package:canteengomain/screens/auth/register_screen.dart';
import 'package:canteengomain/screens/main_shell.dart';
import 'package:canteengomain/screens/menu/menu_screen.dart';
import 'package:canteengomain/screens/food_details/food_details_screen.dart';
import 'package:canteengomain/screens/cart/cart_screen.dart';
import 'package:canteengomain/screens/checkout/checkout_screen.dart';
import 'package:canteengomain/screens/checkout/order_confirmation_screen.dart';
import 'package:canteengomain/screens/orders/order_tracking_screen.dart';
import 'package:canteengomain/screens/orders/order_history_screen.dart';
import 'package:canteengomain/screens/profile/profile_screen.dart';
import 'package:canteengomain/screens/staff/staff_dashboard_screen.dart';
import 'package:canteengomain/screens/staff/staff_order_details_screen.dart';
import 'package:canteengomain/screens/staff/staff_menu_management_screen.dart';
import 'package:canteengomain/screens/staff/staff_add_food_screen.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

void main() {
  runApp(const CanteenGoApp());
}

class CanteenGoApp extends StatelessWidget {
  const CanteenGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FoodProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: _generateRoute,
      ),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.onboarding:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case AppRoutes.login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case AppRoutes.menu:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MenuScreen(),
        );
      case AppRoutes.foodDetails:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FoodDetailsScreen(),
        );
      case AppRoutes.cart:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CartScreen(),
        );
      case AppRoutes.checkout:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CheckoutScreen(),
        );
      case AppRoutes.orderConfirmation:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OrderConfirmationScreen(),
        );
      case AppRoutes.orderTracking:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OrderTrackingScreen(),
        );
      case AppRoutes.orderHistory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OrderHistoryScreen(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case AppRoutes.staffDashboard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffDashboardScreen(),
        );
      case AppRoutes.staffOrders:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffDashboardScreen(),
        );
      case AppRoutes.staffOrderDetails:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffOrderDetailsScreen(),
        );
      case AppRoutes.staffMenuManagement:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffMenuManagementScreen(),
        );
      case AppRoutes.staffAddFood:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffAddFoodScreen(),
        );
      case AppRoutes.staffEditFood:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const StaffEditFoodScreen(),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
    }
  }
}
