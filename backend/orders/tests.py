from django.test import TestCase
from rest_framework.test import APITestCase, APIClient
from rest_framework import status
from rest_framework_simplejwt.tokens import RefreshToken

from .models import Order, OrderItem
from menu.models import FoodCategory, FoodItem
from accounts.models import User


class OrderCreationTest(APITestCase):
    """Tests for order creation."""

    def setUp(self):
        self.client = APIClient()
        self.customer = User.objects.create_user(
            username='customer',
            email='customer@test.com',
            password='TestPass123',
            full_name='Customer User',
            role='student',
        )
        self.category = FoodCategory.objects.create(
            name='Momo',
            description='Dumplings',
        )
        self.food = FoodItem.objects.create(
            name='Veg Momo',
            description='Vegetable momo',
            price=100.00,
            category=self.category,
            is_available=True,
        )
        self.refresh = RefreshToken.for_user(self.customer)
        self.client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {self.refresh.access_token}'
        )

    def test_place_order(self):
        """Test successful order placement."""
        response = self.client.post(
            '/api/orders/',
            {
                'items': [
                    {
                        'food': self.food.id,
                        'quantity': 2,
                    },
                ],
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertTrue(response.data['success'])
        self.assertEqual(response.data['order']['total_amount'], '200.00')
        self.assertEqual(response.data['order']['order_number'], 'CG-0001')

    def test_campus_delivery_requires_location_and_is_saved(self):
        missing_location = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}],
             'fulfilment_type': 'CAMPUS_DELIVERY'},
            format='json',
        )
        self.assertEqual(missing_location.status_code, status.HTTP_400_BAD_REQUEST)

        response = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}],
             'fulfilment_type': 'CAMPUS_DELIVERY',
             'delivery_location': 'Block A, Room 204',
             'payment_method': 'CASH'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['order']['fulfilment_type'], 'CAMPUS_DELIVERY')
        self.assertEqual(response.data['order']['delivery_location'], 'Block A, Room 204')
        self.assertEqual(response.data['order']['payment_method'], 'CASH')

    def test_esewa_is_rejected_until_gateway_is_configured(self):
        response = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}],
             'payment_method': 'ESEWA'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_empty_order_rejected(self):
        """Test that empty orders are rejected."""
        response = self.client.post(
            '/api/orders/',
            {'items': []},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_invalid_quantity(self):
        """Test that invalid quantities are rejected."""
        response = self.client.post(
            '/api/orders/',
            {
                'items': [
                    {
                        'food': self.food.id,
                        'quantity': 0,
                    },
                ],
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_order_total_calculation(self):
        """Test that order total uses database prices."""
        response = self.client.post(
            '/api/orders/',
            {
                'items': [
                    {
                        'food': self.food.id,
                        'quantity': 3,
                    },
                ],
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['order']['total_amount'], '300.00')

    def test_customer_owns_orders(self):
        """Test that customers can only see their own orders."""
        # Place an order
        self.client.post(
            '/api/orders/',
            {
                'items': [
                    {
                        'food': self.food.id,
                        'quantity': 1,
                    },
                ],
            },
            format='json',
        )
        # List orders
        response = self.client.get('/api/orders/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)

    def test_order_numbers_are_unique_and_never_reused(self):
        """Tokens come from unique database ids, even after a deletion."""
        first = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}]},
            format='json',
        )
        self.assertEqual(first.status_code, status.HTTP_201_CREATED)
        first_number = first.data['order']['order_number']
        first_id = first.data['order']['id']
        self.assertEqual(first_number, f'CG-{first_id:04d}')

        Order.objects.filter(pk=first_id).delete()

        second = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}]},
            format='json',
        )
        self.assertEqual(second.status_code, status.HTTP_201_CREATED)
        second_number = second.data['order']['order_number']
        self.assertNotEqual(second_number, first_number)
        self.assertEqual(
            Order.objects.filter(order_number=second_number).count(), 1
        )

    def test_duplicate_food_lines_are_merged(self):
        """The same food twice in one request becomes one line item."""
        response = self.client.post(
            '/api/orders/',
            {'items': [
                {'food': self.food.id, 'quantity': 1},
                {'food': self.food.id, 'quantity': 2},
            ]},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(len(response.data['order']['items']), 1)
        self.assertEqual(response.data['order']['items'][0]['quantity'], 3)
        self.assertEqual(response.data['order']['total_amount'], '300.00')

    def test_quantity_above_limit_rejected(self):
        response = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 101}]},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_unavailable_food_rejected(self):
        self.food.is_available = False
        self.food.save(update_fields=['is_available'])
        response = self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}]},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_student_cannot_view_another_customers_order_detail(self):
        other = User.objects.create_user(
            username='other',
            email='other@test.com',
            password='TestPass123',
            full_name='Other Student',
            role='student',
        )
        order = Order.objects.create(
            order_number='CG-9999',
            customer=other,
            total_amount=10,
        )
        response = self.client.get(f'/api/orders/{order.id}/')
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    def test_staff_order_list_includes_token_and_customer(self):
        self.client.post(
            '/api/orders/',
            {'items': [{'food': self.food.id, 'quantity': 1}]},
            format='json',
        )
        staff = User.objects.create_user(
            username='liststaff',
            email='liststaff@test.com',
            password='TestPass123',
            full_name='List Staff',
            role='staff',
        )
        staff_refresh = RefreshToken.for_user(staff)
        staff_client = APIClient()
        staff_client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {staff_refresh.access_token}'
        )
        response = staff_client.get('/api/staff/orders/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data[0]['order_number'], 'CG-0001')
        self.assertEqual(response.data[0]['customer_name'], 'Customer User')


class OrderStatusTest(APITestCase):
    """Tests for order status management."""

    def setUp(self):
        self.client = APIClient()
        self.staff = User.objects.create_user(
            username='staff',
            email='staff@test.com',
            password='TestPass123',
            full_name='Staff User',
            role='staff',
        )
        self.customer = User.objects.create_user(
            username='customer',
            email='customer@test.com',
            password='TestPass123',
            full_name='Customer User',
            role='student',
        )
        self.category = FoodCategory.objects.create(
            name='Momo',
            description='Dumplings',
        )
        self.food = FoodItem.objects.create(
            name='Veg Momo',
            description='Vegetable momo',
            price=100.00,
            category=self.category,
            is_available=True,
        )

        self.customer_refresh = RefreshToken.for_user(self.customer)
        self.customer_client = APIClient()
        self.customer_client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {self.customer_refresh.access_token}'
        )

        # Place an order as customer
        self.customer_client.post(
            '/api/orders/',
            {
                'items': [
                    {
                        'food': self.food.id,
                        'quantity': 1,
                    },
                ],
            },
            format='json',
        )

        self.staff_refresh = RefreshToken.for_user(self.staff)
        self.staff_client = APIClient()
        self.staff_client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {self.staff_refresh.access_token}'
        )

    def test_staff_can_update_status(self):
        """Test that staff can update order status."""
        # Get order
        response = self.staff_client.get('/api/staff/orders/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        order_id = response.data[0]['id']

        # Update status to PREPARING
        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'PREPARING'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['order']['status'], 'PREPARING')

    def test_student_cannot_update_status(self):
        """Test that students cannot update order status."""
        response = self.staff_client.get('/api/staff/orders/')
        order_id = response.data[0]['id']

        response = self.customer_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'PREPARING'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    def test_staff_can_confirm_cash_payment(self):
        response = self.staff_client.get('/api/staff/orders/')
        order_id = response.data[0]['id']
        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/payment/',
            {'payment_status': 'PAID'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['order']['payment_status'], 'PAID')

    def test_invalid_status_transition(self):
        """Test that invalid status transitions are rejected."""
        response = self.staff_client.get('/api/staff/orders/')
        order_id = response.data[0]['id']

        # Try to jump from RECEIVED to COLLECTED
        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'COLLECTED'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_delivery_uses_delivery_statuses(self):
        """A campus-delivery order must follow the delivery workflow."""
        response = self.customer_client.post(
            '/api/orders/',
            {
                'items': [{'food': self.food.id, 'quantity': 1}],
                'fulfilment_type': 'CAMPUS_DELIVERY',
                'delivery_location': 'Block B, Room 10',
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        order_id = response.data['order']['id']

        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'PREPARING'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)

        # Pickup-only status is rejected for a delivery order.
        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'READY_FOR_PICKUP'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'READY_FOR_DELIVERY'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)

        response = self.staff_client.patch(
            f'/api/staff/orders/{order_id}/status/',
            {'status': 'DELIVERED'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['order']['status'], 'DELIVERED')
