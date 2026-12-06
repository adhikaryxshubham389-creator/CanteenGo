// Unit tests for FoodModel JSON parsing (Django REST Framework payloads)
// and null-safe handling.

import 'package:flutter_test/flutter_test.dart';
import 'package:canteengomain/models/food_model.dart';

void main() {
  group('FoodModel.fromJson', () {
    test('parses a real Django REST Framework food payload', () {
      // Captured verbatim from GET http://127.0.0.1:8000/api/foods/25/
      const payload = {
        'id': 25,
        'name': 'Classic Beef Burger',
        'description': 'Juicy beef patty with lettuce, tomato, and cheese',
        'price': '8.99', // DRF serializes DecimalField as a string
        'image': null,
        'image_url': null,
        'category': 7,
        'category_name': 'Burgers',
        'is_available': true,
        'created_at': '2026-11-27T19:51:37.402017+05:45',
        'updated_at': '2026-11-27T19:51:37.402046+05:45',
      };

      final food = FoodModel.fromJson(payload);

      expect(food.id, 25);
      expect(food.name, 'Classic Beef Burger');
      expect(
        food.description,
        'Juicy beef patty with lettuce, tomato, and cheese',
      );
      expect(food.price, 8.99);
      expect(food.image, isNull);
      expect(food.categoryId, 7);
      expect(food.categoryName, 'Burgers');
      expect(food.isAvailable, isTrue);
      expect(food.createdAt, isNotNull);
      expect(food.updatedAt, isNotNull);
    });

    test('handles null and missing fields safely (no _TypeError)', () {
      final food = FoodModel.fromJson(const {
        'id': null,
        'name': null,
        'description': null,
        'price': null,
        'image': null,
        'image_url': null,
        'category': null,
        'category_name': null,
        'is_available': null,
        'created_at': null,
        'updated_at': null,
      });

      expect(food.id, 0);
      expect(food.name, '');
      expect(food.description, '');
      expect(food.price, 0.0);
      expect(food.image, isNull);
      expect(food.categoryId, 0);
      expect(food.categoryName, '');
      expect(food.isAvailable, isTrue); // safe default
      expect(food.createdAt, isNull);
      expect(food.updatedAt, isNull);
    });

    test('handles an empty map', () {
      final food = FoodModel.fromJson(const {});
      expect(food.name, '');
      expect(food.price, 0.0);
      expect(food.isAvailable, isTrue);
    });

    test('handles numeric price as number and numeric string', () {
      expect(
        FoodModel.fromJson(const {'id': 1, 'name': 'x', 'price': 150}).price,
        150.0,
      );
      expect(
        FoodModel.fromJson(const {'id': 1, 'name': 'x', 'price': '150.00'})
            .price,
        150.0,
      );
      expect(
        FoodModel.fromJson(const {'id': 1, 'name': 'x', 'price': 'oops'}).price,
        0.0,
      );
    });

    test('uses image_url when image is null', () {
      final food = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': null,
        'image_url': 'http://example.com/x.jpg',
      });
      expect(food.image, 'http://example.com/x.jpg');
    });

    test('prefers an absolute image_url over a raw relative image', () {
      final food = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': 'media/food_images/x.jpg',
        'image_url': 'http://localhost:8000/media/food_images/x.jpg',
      });
      expect(food.image, 'http://localhost:8000/media/food_images/x.jpg');
    });

    test('uses image_url when raw image is an empty string', () {
      final food = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': '',
        'image_url': 'http://example.com/x.jpg',
      });
      expect(food.image, 'http://example.com/x.jpg');
    });

    test('treats empty image values as no image', () {
      final food = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': ' ',
        'image_url': '',
      });
      expect(food.image, isNull);
    });

    test('resolves relative media URLs against the backend origin', () {
      final rootRelative = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': '/media/food_images/x.jpg',
      });
      expect(
        rootRelative.image,
        'http://10.0.2.2:8000/media/food_images/x.jpg',
      );

      final relative = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'image': 'media/food_images/x.jpg',
      });
      expect(relative.image, 'http://10.0.2.2:8000/media/food_images/x.jpg');
    });

    test('category_id fallback when category is null', () {
      final food = FoodModel.fromJson(const {
        'id': 1,
        'name': 'x',
        'category': null,
        'category_id': 9,
      });
      expect(food.categoryId, 9);
    });
  });

  group('FoodModel.tryParse', () {
    test('returns null for null', () {
      expect(FoodModel.tryParse(null), isNull);
    });

    test('returns null for non-FoodModel, non-map values', () {
      expect(FoodModel.tryParse('Veg Momo'), isNull);
      expect(FoodModel.tryParse(42), isNull);
      expect(FoodModel.tryParse(<dynamic>[]), isNull);
    });

    test('returns the same instance for a FoodModel', () {
      final food = FoodModel(
        id: 1,
        name: 'Veg Momo',
        description: '',
        price: 100,
        categoryId: 1,
        categoryName: 'Momo',
        isAvailable: true,
      );
      expect(identical(FoodModel.tryParse(food), food), isTrue);
    });

    test('parses a JSON map into a FoodModel', () {
      final food = FoodModel.tryParse(const {
        'id': 1,
        'name': 'Veg Momo',
        'price': '100.00',
        'category': 1,
      });
      expect(food, isNotNull);
      expect(food!.name, 'Veg Momo');
      expect(food.price, 100.0);
    });
  });
}
