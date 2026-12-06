/// Order item model (item within an order)
class OrderItemModel {
  final int id;
  final int orderId;
  final int foodId;
  final String foodName;
  final int quantity;
  final double price;
  final double subtotal;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  /// Create OrderItemModel from JSON
  static int _toInt(dynamic v, [int fallback = 0]) {
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? fallback;
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: _toInt(json['id']),
      orderId: _toInt(json['order'] ?? json['order_id']),
      foodId: _toInt(json['food'] ?? json['food_id']),
      foodName: json['food_name']?.toString() ?? '',
      quantity: _toInt(json['quantity'], 1),
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      subtotal: double.tryParse(json['subtotal']?.toString() ?? '') ?? 0.0,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order': orderId,
      'food': foodId,
      'food_name': foodName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
    };
  }

  @override
  String toString() {
    return 'OrderItemModel(id: $id, food: $foodName, qty: $quantity)';
  }
}

/// Order model
class OrderModel {
  final int id;
  final String orderNumber;
  final int customerId;
  final String customerName;
  final double totalAmount;
  final String status;
  final String fulfilmentType;
  final String deliveryLocation;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.totalAmount,
    required this.status,
    this.fulfilmentType = 'PICKUP',
    this.deliveryLocation = '',
    this.paymentMethod = 'CASH',
    this.paymentStatus = 'PENDING',
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  /// Create OrderModel from JSON
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    int toInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? 0;
    DateTime? toDate(dynamic v) =>
        v is String ? DateTime.tryParse(v) : null;
    return OrderModel(
      id: toInt(json['id']),
      orderNumber: json['order_number']?.toString() ?? '',
      customerId: toInt(json['customer'] ?? json['customer_id']),
      customerName: json['customer_name']?.toString() ?? '',
      totalAmount: double.tryParse(json['total_amount']?.toString() ?? '') ?? 0.0,
      status: json['status']?.toString() ?? 'RECEIVED',
      fulfilmentType: json['fulfilment_type']?.toString() ?? 'PICKUP',
      deliveryLocation: json['delivery_location']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? 'CASH',
      paymentStatus: json['payment_status']?.toString() ?? 'PENDING',
      createdAt: toDate(json['created_at']),
      updatedAt: toDate(json['updated_at']),
      items: json['items'] is List
          ? (json['items'] as List)
              .whereType<Map<String, dynamic>>()
              .map(OrderItemModel.fromJson)
              .toList()
          : const [],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer': customerId,
      'customer_name': customerName,
      'total_amount': totalAmount,
      'status': status,
      'fulfilment_type': fulfilmentType,
      'delivery_location': deliveryLocation,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  /// Get display color for status
  int get statusColor {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
        return 0xFFF47B35; // Orange
      case 'PREPARING':
        return 0xFFFF9800; // Amber
      case 'READY_FOR_PICKUP':
      case 'READY_FOR_DELIVERY':
        return 0xFF4CAF50; // Green
      case 'COLLECTED':
      case 'DELIVERED':
      case 'CANCELLED':
        return 0xFF243247; // Navy
      default:
        return 0xFF737373;
    }
  }

  /// Get human-readable status
  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
        return 'Received';
      case 'PREPARING':
        return 'Preparing';
      case 'READY_FOR_PICKUP':
        return 'Ready for Pickup';
      case 'COLLECTED':
        return 'Collected';
      case 'READY_FOR_DELIVERY':
        return 'Ready for Delivery';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  @override
  String toString() {
    return 'OrderModel(id: $id, number: $orderNumber, status: $status, total: $totalAmount)';
  }
}
