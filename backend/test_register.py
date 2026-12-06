import json
from django.test import Client

client = Client()

data = {
    'full_name': 'Test User',
    'email': 'test@example.com',
    'password': 'testpass123',
    'confirm_password': 'testpass123',
    'phone_number': '1234567890',
    'role': 'student',
}

response = client.post('/api/auth/register/', data=json.dumps(data), content_type='application/json')
print(f'Status: {response.status_code}')
print(f'Response: {response.content.decode()}')
