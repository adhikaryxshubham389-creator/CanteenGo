import urllib.request
import json

print("=== Checking Django Server ===")
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    print(f'Django server: RUNNING (Status: {r.status})')
except Exception as e:
    print(f'Django server: NOT RUNNING - {e}')

print("\n=== Testing Registration ===")
data = json.dumps({
    'full_name': 'Web Test User',
    'email': 'webtest@example.com',
    'password': 'WebPass123',
    'confirm_password': 'WebPass123',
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
    print(f'Response: {response.read().decode()[:300]}')
except urllib.error.HTTPError as e:
    print(f'Registration HTTP Error: {e.code}')
    print(f'Response: {e.read().decode()[:300]}')
except Exception as e:
    print(f'Registration Error: {e}')

print("\n=== Testing Login ===")
login_data = json.dumps({
    'email': 'webtest@example.com',
    'password': 'WebPass123',
}).encode('utf-8')

login_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=login_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(login_req, timeout=10)
    print(f'Login Status: {response.status}')
    print(f'Response: {response.read().decode()[:300]}')
except urllib.error.HTTPError as e:
    print(f'Login HTTP Error: {e.code}')
    print(f'Response: {e.read().decode()[:300]}')
except Exception as e:
    print(f'Login Error: {e}')
