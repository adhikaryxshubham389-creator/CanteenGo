import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/core/constants/app_constants.dart';

/// Order service for handling order-related API calls
class OrderService {
  OrderService._();
  static final OrderService instance = OrderService._();

  final ApiService _api = ApiService.instance;

  /// Place a new order
  Future<OrderModel> placeOrder({
    required List<Map<String, dynamic>> items,
    required String fulfilmentType,
    String deliveryLocation = '',
    required String paymentMethod,
  }) async {
    final response = await _api.post(
      AppConstants.orders,
      body: {
        'items': items,
        'fulfilment_type': fulfilmentType,
        'delivery_location': deliveryLocation,
        'payment_method': paymentMethod,
      },
      requireAuth: true,
    );
    final orderJson = response is Map<String, dynamic> ? response['order'] : null;
    if (orderJson is! Map<String, dynamic>) {
      throw StateError('The order API returned an invalid order response.');
    }
    return OrderModel.fromJson(orderJson);
  }

  List<OrderModel> _parseOrderList(dynamic response) {
    if (response == null) return const <OrderModel>[];
    final raw = response is Map ? response['results'] : response;
    if (raw is! List) {
      throw StateError('The orders API returned an invalid response.');
    }
    final orders = <OrderModel>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) orders.add(OrderModel.fromJson(item));
    }
    return orders;
  }

  /// Get customer's orders
  Future<List<OrderModel>> getCustomerOrders() async {
    final response = await _api.get(
      AppConstants.orders,
      requireAuth: true,
    );
    return _parseOrderList(response);
  }

  /// Get a single order by ID
  Future<OrderModel> getOrderById(int orderId) async {
    final response = await _api.get(
      '${AppConstants.orders}$orderId/',
      requireAuth: true,
    );
    final json = response is Map<String, dynamic> && response['order'] is Map
        ? Map<String, dynamic>.from(response['order'] as Map)
        : response;
    if (json is! Map<String, dynamic>) {
      throw StateError('The order API returned an invalid response.');
    }
    return OrderModel.fromJson(json);
  }

  /// Get all orders (staff/admin only)
  Future<List<OrderModel>> getAllOrders() async {
    final response = await _api.get(
      AppConstants.staffOrders,
      requireAuth: true,
    );
    return _parseOrderList(response);
  }

  /// Update order status (staff/admin only)
  Future<OrderModel> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    final response = await _api.patch(
      '${AppConstants.staffOrders}$orderId/status/',
      body: {
        'status': status,
      },
      requireAuth: true,
    );
    final orderJson = response is Map<String, dynamic> ? response['order'] : null;
    if (orderJson is! Map<String, dynamic>) {
      throw StateError('The order status API returned an invalid order response.');
    }
    return OrderModel.fromJson(orderJson);
  }

  /// Record cash received by staff. Online payment confirmation must come from eSewa.
  Future<OrderModel> markCashPaymentPaid(int orderId) async {
    final response = await _api.patch(
      '${AppConstants.staffOrders}$orderId/payment/',
      body: {'payment_status': 'PAID'},
      requireAuth: true,
    );
    final orderJson = response is Map<String, dynamic> ? response['order'] : null;
    if (orderJson is! Map<String, dynamic>) {
      throw StateError('The cash payment API returned an invalid response.');
    }
    return OrderModel.fromJson(orderJson);
  }

  /// Mark order as collected (staff/admin only)
  Future<OrderModel> markCollected(int orderId) async {
    return updateOrderStatus(orderId: orderId, status: 'COLLECTED');
  }
}
