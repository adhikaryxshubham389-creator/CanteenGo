@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== Testing Django registration endpoint ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py shell -c "
import json
from django.test import Client
from django.urls import reverse

client = Client()

# Try to register a new user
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
" 2>&1
echo "=== Done ==="