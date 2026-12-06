import urllib.request
import json

data = json.dumps({
    'full_name': 'Test User',
    'email': 'urgenttest@example.com',
    'password': 'testpass123',
    'confirm_password': 'testpass123',
    'phone_number': '1234567890',
    'role': 'student',
}).encode('utf-8')

req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/register/',
    data=data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(req, timeout=10)
    print(f'Status: {response.status}')
    print(f'Response: {response.read().decode()[:500]}')
except urllib.error.HTTPError as e:
    print(f'HTTP Error: {e.code}')
    print(f'Response: {e.read().decode()[:500]}')
except Exception as e:
    print(f'Error: {e}')
