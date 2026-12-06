import 'package:flutter_test/flutter_test.dart';
import 'package:canteengomain/models/order_model.dart';
import 'package:canteengomain/models/user_model.dart';

void main() {
  group('OrderModel.fromJson', () {
    test('parses a real Django REST Framework order payload', () {
      final order = OrderModel.fromJson(const {
        'id': 7,
        'order_number': 'CG-0007',
        'customer': 3,
        'customer_name': 'Customer User',
        'total_amount': '325.00',
        'status': 'READY_FOR_DELIVERY',
        'fulfilment_type': 'CAMPUS_DELIVERY',
        'delivery_location': 'Block A, Room 204',
        'payment_method': 'CASH',
        'payment_status': 'PENDING',
        'created_at': '2026-12-05T14:58:39.694151+05:45',
        'updated_at': '2026-12-05T15:01:00.000000+05:45',
        'items': [
          {
            'id': 11,
            'food': 2,
            'food_name': 'Chicken Momo',
            'quantity': 2,
            'price': '150.00',
            'subtotal': '300.00',
          },
          {
            'id': 12,
            'food': 20,
            'food_name': 'Milk Tea',
            'quantity': 1,
            'price': '25.00',
            'subtotal': '25.00',
          },
        ],
      });

      expect(order.id, 7);
      expect(order.orderNumber, 'CG-0007');
      expect(order.customerId, 3);
      expect(order.customerName, 'Customer User');
      expect(order.totalAmount, 325.0);
      expect(order.status, 'READY_FOR_DELIVERY');
      expect(order.statusLabel, 'Ready for Delivery');
      expect(order.fulfilmentType, 'CAMPUS_DELIVERY');
      expect(order.deliveryLocation, 'Block A, Room 204');
      expect(order.paymentMethod, 'CASH');
      expect(order.paymentStatus, 'PENDING');
      expect(order.createdAt, isNotNull);
      expect(order.items.length, 2);
      expect(order.items.first.foodName, 'Chicken Momo');
      expect(order.items.first.subtotal, 300.0);
    });

    test('handles missing and null fields safely', () {
      final order = OrderModel.fromJson(const {
        'id': null,
        'order_number': null,
        'customer': null,
        'customer_name': null,
        'total_amount': null,
        'status': null,
        'items': null,
      });

      expect(order.id, 0);
      expect(order.orderNumber, '');
      expect(order.customerName, '');
      expect(order.totalAmount, 0);
      expect(order.status, 'RECEIVED');
      expect(order.fulfilmentType, 'PICKUP');
      expect(order.paymentMethod, 'CASH');
      expect(order.paymentStatus, 'PENDING');
      expect(order.items, isEmpty);
      expect(order.createdAt, isNull);
    });

    test('maps every known status to a readable label', () {
      OrderModel withStatus(String status) =>
          OrderModel.fromJson({'id': 1, 'status': status});

      expect(withStatus('RECEIVED').statusLabel, 'Received');
      expect(withStatus('PREPARING').statusLabel, 'Preparing');
      expect(withStatus('READY_FOR_PICKUP').statusLabel, 'Ready for Pickup');
      expect(withStatus('READY_FOR_DELIVERY').statusLabel, 'Ready for Delivery');
      expect(withStatus('COLLECTED').statusLabel, 'Collected');
      expect(withStatus('DELIVERED').statusLabel, 'Delivered');
      expect(withStatus('CANCELLED').statusLabel, 'Cancelled');
    });
  });

  group('UserModel.fromJson', () {
    test('parses a DRF user payload', () {
      final user = UserModel.fromJson(const {
        'id': 15,
        'full_name': 'Shubham Adhikari',
        'email': 'shubham@gmail.com',
        'phone_number': '9800000000',
        'role': 'student',
        'profile_image': null,
        'created_at': '2026-11-27T19:51:37.402017+05:45',
      });

      expect(user.id, 15);
      expect(user.fullName, 'Shubham Adhikari');
      expect(user.email, 'shubham@gmail.com');
      expect(user.role, 'student');
      expect(user.isStaff, isFalse);
      expect(user.createdAt, isNotNull);
    });

    test('tolerates a string id and missing fields', () {
      final user = UserModel.fromJson(const {
        'id': '4',
        'role': 'staff',
      });

      expect(user.id, 4);
      expect(user.fullName, '');
      expect(user.email, '');
      expect(user.isStaff, isTrue);
    });
  });
}
