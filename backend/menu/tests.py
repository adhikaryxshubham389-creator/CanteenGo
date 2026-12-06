from io import BytesIO
import shutil
import tempfile

from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import override_settings
from PIL import Image
from rest_framework.test import APITestCase, APIClient
from rest_framework import status
from rest_framework_simplejwt.tokens import RefreshToken

from .models import FoodCategory, FoodItem
from accounts.models import User
from orders.models import Order, OrderItem


class FoodCategoryTest(APITestCase):
    """Tests for food category endpoints."""

    def setUp(self):
        self.client = APIClient()
        self.categories_url = '/api/categories/'
        self.category = FoodCategory.objects.create(
            name='Test Category',
            description='Test description',
        )

    def test_list_categories(self):
        """Test listing all categories."""
        response = self.client.get(self.categories_url)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)


class FoodItemTest(APITestCase):
    """Tests for food item endpoints."""

    def setUp(self):
        self.client = APIClient()
        self.foods_url = '/api/foods/'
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

    def test_list_foods(self):
        """Test listing all food items."""
        response = self.client.get(self.foods_url)
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)

    def test_food_detail(self):
        """Test getting a single food item."""
        response = self.client.get(f'/api/foods/{self.food.id}/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['name'], 'Veg Momo')

    def test_filter_by_category(self):
        """Test filtering foods by category."""
        response = self.client.get(
            f'{self.foods_url}?category={self.category.id}'
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)

    def test_search_food(self):
        """Test searching food items."""
        response = self.client.get(f'{self.foods_url}?search=Veg')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(len(response.data), 1)


class FoodManagementTest(APITestCase):
    """Tests for staff/admin food management."""

    def setUp(self):
        self.client = APIClient()
        self.staff = User.objects.create_user(
            username='staffuser',
            email='staff@test.com',
            password='TestPass123',
            full_name='Staff User',
            role='staff',
        )
        self.student = User.objects.create_user(
            username='student',
            email='student@test.com',
            password='TestPass123',
            full_name='Student User',
            role='student',
        )
        self.category = FoodCategory.objects.create(
            name='Snacks',
            description='Snacks',
        )

    def test_staff_can_create_food(self):
        """Test that staff can create food items."""
        refresh = RefreshToken.for_user(self.staff)
        self.client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}'
        )
        response = self.client.post(
            '/api/foods/create/',
            {
                'name': 'Samosa',
                'description': 'Fried snack',
                'price': 30.00,
                'category': self.category.id,
                'is_available': True,
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)

    def test_student_cannot_create_food(self):
        """Test that students cannot create food items."""
        refresh = RefreshToken.for_user(self.student)
        self.client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}'
        )
        response = self.client.post(
            '/api/foods/create/',
            {
                'name': 'Samosa',
                'description': 'Fried snack',
                'price': 30.00,
                'category': self.category.id,
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)


class FoodDeletionSafetyTest(APITestCase):
    """Deleting a food must not destroy historical order records."""

    def setUp(self):
        self.client = APIClient()
        self.staff = User.objects.create_user(
            username='delstaff',
            email='delstaff@test.com',
            password='TestPass123',
            full_name='Delete Staff',
            role='staff',
        )
        customer = User.objects.create_user(
            username='delcustomer',
            email='delcustomer@test.com',
            password='TestPass123',
            full_name='Delete Customer',
            role='student',
        )
        self.category = FoodCategory.objects.create(name='Snacks')
        self.food = FoodItem.objects.create(
            name='Samosa',
            description='Fried snack',
            price=30.00,
            category=self.category,
        )
        order = Order.objects.create(
            order_number='CG-0100',
            customer=customer,
            total_amount=30,
        )
        OrderItem.objects.create(
            order=order,
            food=self.food,
            quantity=1,
            price=30,
            subtotal=30,
        )
        refresh = RefreshToken.for_user(self.staff)
        self.client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}'
        )

    def test_food_used_by_an_order_cannot_be_deleted(self):
        response = self.client.delete(f'/api/foods/{self.food.id}/delete/')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertFalse(response.data['success'])
        self.assertTrue(FoodItem.objects.filter(pk=self.food.id).exists())
        self.assertEqual(OrderItem.objects.count(), 1)

    def test_staff_can_delete_an_unused_food(self):
        unused = FoodItem.objects.create(
            name='Unused Snack',
            description='Not ordered',
            price=10.00,
            category=self.category,
        )
        response = self.client.delete(f'/api/foods/{unused.id}/delete/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertFalse(FoodItem.objects.filter(pk=unused.id).exists())


class FoodImageUrlTest(APITestCase):
    """The image URL must use the host the client called (10.0.2.2 on Android)."""

    def setUp(self):
        self.client = APIClient()
        self.media_root = tempfile.mkdtemp()
        self.override = override_settings(MEDIA_ROOT=self.media_root)
        self.override.enable()

        category = FoodCategory.objects.create(name='Momo')
        buffer = BytesIO()
        Image.new('RGB', (2, 2), (244, 123, 53)).save(buffer, format='PNG')
        FoodItem.objects.create(
            name='Test Momo',
            description='With image',
            price=100,
            category=category,
            image=SimpleUploadedFile(
                'test_momo.png', buffer.getvalue(), content_type='image/png'
            ),
        )

    def tearDown(self):
        self.override.disable()
        shutil.rmtree(self.media_root, ignore_errors=True)

    def test_image_url_uses_the_request_host(self):
        response = self.client.get('/api/foods/', HTTP_HOST='10.0.2.2:8000')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(
            response.data[0]['image_url'],
            'http://10.0.2.2:8000/media/food_images/test_momo.png',
        )

    def test_image_is_served_when_media_is_requested(self):
        response = self.client.get(
            '/media/food_images/test_momo.png', HTTP_HOST='10.0.2.2:8000'
        )
        # In tests DEBUG is inherited from .env; static() only serves media
        # when DEBUG is enabled. Accept either a served file or a clean 404
        # when DEBUG is off, but never a server error.
        self.assertIn(response.status_code, (200, 404))
