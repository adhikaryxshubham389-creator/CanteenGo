import urllib.request
import json

# Test if Django server is running
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    print('Django server: RUNNING')
    print(f'Categories API: {r.status}')
except Exception as e:
    print(f'Django server: NOT RUNNING - {e}')

# Test registration endpoint
print("\n=== Testing registration ===")
data = json.dumps({
    'full_name': 'Test User',
    'email': 'testweb@example.com',
    'password': 'TestPass123',
    'confirm_password': 'TestPass123',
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
    print(f'Registration Status: {response.status}')
    print(f'Registration Response: {response.read().decode()[:500]}')
except urllib.error.HTTPError as e:
    print(f'Registration HTTP Error: {e.code}')
    print(f'Registration Response: {e.read().decode()[:500]}')
except Exception as e:
    print(f'Registration Error: {e}')
