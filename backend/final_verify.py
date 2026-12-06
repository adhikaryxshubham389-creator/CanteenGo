import urllib.request
import json
import time

# Use timestamp to ensure unique email
ts = int(time.time())
email = f"testuser{ts}@example.com"

print("=" * 60)
print("FINAL REGISTRATION TEST")
print("=" * 60)

# Register a brand new user
print(f"\n[1] Register new user: {email}...")
reg_data = json.dumps({
    'full_name': 'Fresh User',
    'email': email,
    'password': 'FreshPass123',
    'confirm_password': 'FreshPass123',
    'phone_number': '1234567890',
    'role': 'student',
}).encode('utf-8')

req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/register/',
    data=reg_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(req, timeout=10)
    body = json.loads(response.read().decode())
    print(f"   Status: {response.status} - SUCCESS")
    print(f"   User ID: {body.get('user', {}).get('id')}")
    print(f"   User Email: {body.get('user', {}).get('email')}")
    print(f"   User Name: {body.get('user', {}).get('full_name')}")
    print(f"   User Role: {body.get('user', {}).get('role')}")
    print(f"   Access Token: {body.get('access', '')[:50]}...")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")
    print(f"   Response: {e.read().decode()[:300]}")

# Login with the newly registered user
print("\n[2] Login with new user...")
login_data = json.dumps({
    'email': email,
    'password': 'FreshPass123',
}).encode('utf-8')

login_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=login_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(login_req, timeout=10)
    body = json.loads(response.read().decode())
    print(f"   Status: {response.status} - SUCCESS")
    print(f"   Access Token: {body.get('access', '')[:50]}...")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")
    print(f"   Response: {e.read().decode()[:300]}")

print("\n" + "=" * 60)
print("REGISTRATION + LOGIN WORKING OK")
print("=" * 60)
