from django.test import TestCase
from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase, APIClient
from rest_framework import status
from rest_framework_simplejwt.tokens import RefreshToken

User = get_user_model()


class UserRegistrationTest(APITestCase):
    """Tests for user registration."""

    def setUp(self):
        self.client = APIClient()
        self.register_url = '/api/auth/register/'
        self.valid_payload = {
            'full_name': 'Test Student',
            'email': 'student@test.com',
            'password': 'TestPass123',
            'confirm_password': 'TestPass123',
            'phone_number': '9876543210',
            'role': 'student',
        }

    def test_valid_registration(self):
        """Test successful user registration."""
        response = self.client.post(
            self.register_url,
            self.valid_payload,
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertTrue(response.data['success'])
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)

    def test_public_registration_cannot_assign_staff_or_admin_role(self):
        payload = self.valid_payload.copy()
        payload['email'] = 'escalation@test.com'
        payload['role'] = 'admin'
        response = self.client.post(self.register_url, payload, format='json')
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['user']['role'], 'student')

    def test_invalid_password_match(self):
        """Test that non-matching passwords are rejected."""
        payload = self.valid_payload.copy()
        payload['confirm_password'] = 'DifferentPass123'
        response = self.client.post(
            self.register_url,
            payload,
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_duplicate_email(self):
        """Test that duplicate emails are rejected."""
        self.client.post(self.register_url, self.valid_payload, format='json')
        response = self.client.post(
            self.register_url,
            self.valid_payload,
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)


class UserLoginTest(APITestCase):
    """Tests for user login."""

    def setUp(self):
        self.client = APIClient()
        self.login_url = '/api/auth/login/'
        self.user_data = {
            'full_name': 'Test User',
            'email': 'login@test.com',
            'password': 'TestPass123',
            'confirm_password': 'TestPass123',
            'role': 'student',
        }
        self.client.post(
            '/api/auth/register/',
            self.user_data,
            format='json',
        )

    def test_valid_login(self):
        """Test successful login."""
        response = self.client.post(
            self.login_url,
            {
                'email': 'login@test.com',
                'password': 'TestPass123',
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data['success'])
        self.assertIn('access', response.data)

    def test_invalid_login(self):
        """Test failed login with wrong credentials."""
        response = self.client.post(
            self.login_url,
            {
                'email': 'login@test.com',
                'password': 'WrongPassword',
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)


class UserProfileTest(APITestCase):
    """Tests for user profile endpoints."""

    def setUp(self):
        self.client = APIClient()
        self.user = User.objects.create_user(
            username='profileuser',
            email='profile@test.com',
            password='TestPass123',
            full_name='Profile User',
            role='student',
        )
        refresh = RefreshToken.for_user(self.user)
        self.client.credentials(
            HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}'
        )

    def test_get_profile(self):
        """Test retrieving user profile."""
        response = self.client.get('/api/auth/profile/')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['user']['email'], 'profile@test.com')

    def test_change_password_requires_current_password_and_updates_hash(self):
        response = self.client.post('/api/auth/change-password/', {
            'current_password': 'TestPass123',
            'new_password': 'NewSecurePass123',
            'confirm_password': 'NewSecurePass123',
        }, format='json')
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.user.refresh_from_db()
        self.assertTrue(self.user.check_password('NewSecurePass123'))

    def test_update_profile(self):
        """Test updating user profile."""
        response = self.client.patch(
            '/api/auth/profile/update/',
            {
                'full_name': 'Updated Name',
                'email': 'updated@test.com',
            },
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['user']['full_name'], 'Updated Name')

    def test_profile_update_cannot_escalate_role(self):
        response = self.client.patch(
            '/api/auth/profile/update/',
            {'role': 'admin'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.user.refresh_from_db()
        self.assertEqual(self.user.role, 'student')

    def test_profile_requires_authentication(self):
        anonymous = APIClient()
        response = anonymous.get('/api/auth/profile/')
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)


class TokenLifecycleTest(APITestCase):
    """Tests for refresh-token rotation, logout blacklisting and access control."""

    def setUp(self):
        self.client = APIClient()
        self.user = User.objects.create_user(
            username='tokenuser',
            email='token@test.com',
            password='TestPass123',
            full_name='Token User',
            role='student',
        )
        response = self.client.post(
            '/api/auth/login/',
            {'email': 'token@test.com', 'password': 'TestPass123'},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.access = response.data['access']
        self.refresh = response.data['refresh']

    def test_refresh_rotates_and_returns_new_refresh_token(self):
        response = self.client.post(
            '/api/auth/token/refresh/',
            {'refresh': self.refresh},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)
        self.assertIn('refresh', response.data)
        new_refresh = response.data['refresh']
        self.assertNotEqual(new_refresh, self.refresh)

        # The rotated (old) token is blacklisted.
        old_again = self.client.post(
            '/api/auth/token/refresh/',
            {'refresh': self.refresh},
            format='json',
        )
        self.assertEqual(old_again.status_code, status.HTTP_401_UNAUTHORIZED)

        # The new one still works.
        new_again = self.client.post(
            '/api/auth/token/refresh/',
            {'refresh': new_refresh},
            format='json',
        )
        self.assertEqual(new_again.status_code, status.HTTP_200_OK)

    def test_logout_blacklists_refresh_token(self):
        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {self.access}')
        response = self.client.post(
            '/api/auth/logout/',
            {'refresh': self.refresh},
            format='json',
        )
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertTrue(response.data['success'])

        reuse = APIClient().post(
            '/api/auth/token/refresh/',
            {'refresh': self.refresh},
            format='json',
        )
        self.assertEqual(reuse.status_code, status.HTTP_401_UNAUTHORIZED)
