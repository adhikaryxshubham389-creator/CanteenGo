import 'package:flutter/foundation.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/services/api_service.dart';
import 'package:canteengomain/services/order_service.dart';

/// Order provider for managing orders
class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService.instance;

  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  static String _errorMessageFor(Object error, String fallback) {
    if (error is ApiException) return error.message;
    return fallback;
  }

  /// Get orders by status
  List<OrderModel> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  /// Get pending orders (RECEIVED or PREPARING)
  List<OrderModel> get pendingOrders {
    return _orders.where((order) {
      final s = order.status.toUpperCase();
      return s == 'RECEIVED' || s == 'PREPARING';
    }).toList();
  }

  /// Get ready for pickup orders
  List<OrderModel> get readyForPickupOrders {
    return _orders.where((order) {
      final status = order.status.toUpperCase();
      return status == 'READY_FOR_PICKUP' || status == 'READY_FOR_DELIVERY';
    }).toList();
  }

  /// Load customer's orders
  Future<void> loadCustomerOrders() async {
    _setLoading(true);
    _setError(null);

    try {
      _orders = await _orderService.getCustomerOrders();
      _setLoading(false);
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to load orders'));
      _setLoading(false);
    }
  }

  /// Place a new order
  Future<OrderModel?> placeOrder({
    required List<Map<String, dynamic>> items,
    required String fulfilmentType,
    String deliveryLocation = '',
    required String paymentMethod,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final order = await _orderService.placeOrder(
        items: items,
        fulfilmentType: fulfilmentType,
        deliveryLocation: deliveryLocation,
        paymentMethod: paymentMethod,
      );
      _orders.insert(0, order);
      _currentOrder = order;
      _setLoading(false);
      notifyListeners();
      return order;
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to place order'));
      _setLoading(false);
      return null;
    }
  }

  /// Load a specific order by ID
  Future<OrderModel?> loadOrderById(int orderId) async {
    _setLoading(true);
    _setError(null);

    try {
      final order = await _orderService.getOrderById(orderId);
      _currentOrder = order;
      final index = _orders.indexWhere((o) => o.id == order.id);
      if (index >= 0) _orders[index] = order;
      _setLoading(false);
      return order;
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to load order'));
      _setLoading(false);
      return null;
    }
  }

  /// Load all orders (staff/admin only)
  Future<void> loadAllOrders() async {
    _setLoading(true);
    _setError(null);

    try {
      _orders = await _orderService.getAllOrders();
      _setLoading(false);
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to load orders'));
      _setLoading(false);
    }
  }

  /// Update order status (staff/admin only)
  Future<bool> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedOrder = await _orderService.updateOrderStatus(
        orderId: orderId,
        status: status,
      );

      // Update in local list
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index >= 0) {
        _orders[index] = updatedOrder;
      }

      _currentOrder = updatedOrder;

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to update order status'));
      _setLoading(false);
      return false;
    }
  }

  /// Mark a cash payment as received by staff.
  Future<bool> markCashPaymentPaid(int orderId) async {
    _setLoading(true);
    _setError(null);
    try {
      final updatedOrder = await _orderService.markCashPaymentPaid(orderId);
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) _orders[index] = updatedOrder;
      _currentOrder = updatedOrder;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(_errorMessageFor(e, 'Failed to update payment'));
      _setLoading(false);
      return false;
    }
  }

  /// Mark order as collected
  Future<bool> markCollected(int orderId) async {
    return updateOrderStatus(orderId: orderId, status: 'COLLECTED');
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
