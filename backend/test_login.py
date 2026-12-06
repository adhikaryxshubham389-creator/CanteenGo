import urllib.request
import json

# Test login
data = json.dumps({
    'email': 'urgenttest@example.com',
    'password': 'testpass123',
}).encode('utf-8')

req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(req, timeout=10)
    print(f'Login Status: {response.status}')
    print(f'Login Response: {response.read().decode()[:500]}')
except urllib.error.HTTPError as e:
    print(f'Login Error: {e.code}')
    print(f'Login Response: {e.read().decode()[:500]}')
except Exception as e:
    print(f'Error: {e}')
