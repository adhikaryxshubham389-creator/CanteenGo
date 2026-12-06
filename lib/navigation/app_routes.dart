/// App route names for CanteenGo navigation
class AppRoutes {
  AppRoutes._();

  // Auth routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';

  // Customer routes
  static const String home = '/home';
  static const String menu = '/menu';
  static const String foodDetails = '/food-details';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation';
  static const String orderTracking = '/order-tracking';
  static const String orderHistory = '/order-history';
  static const String profile = '/profile';

  // Staff routes
  static const String staffDashboard = '/staff-dashboard';
  static const String staffOrders = '/staff-orders';
  static const String staffOrderDetails = '/staff-order-details';
  static const String staffMenuManagement = '/staff-menu-management';
  static const String staffAddFood = '/staff-add-food';
  static const String staffEditFood = '/staff-edit-food';
  static const String staffLogin = '/staff-login';

  // Admin routes
  static const String adminDashboard = '/admin-dashboard';
  static const String adminUserManagement = '/admin-user-management';
}
