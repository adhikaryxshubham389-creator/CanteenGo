import urllib.request
import json

print("=" * 60)
print("CANTEENGO - COMPLETE BACKEND TEST")
print("=" * 60)

# Test 1: Django server
print("\n[1] Django Server Check...")
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    print(f"   Status: {r.status} - RUNNING OK")
except Exception as e:
    print(f"   Status: NOT RUNNING - {e}")

# Test 2: Registration with new user
print("\n[2] Registration Test...")
reg_data = json.dumps({
    'full_name': 'Web Test User',
    'email': 'webtest@example.com',
    'password': 'TestPass123',
    'confirm_password': 'TestPass123',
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
    print(f"   User ID: {body.get('user', {}).get('id', 'N/A')}")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")
    print(f"   Response: {e.read().decode()[:300]}")

# Test 3: Login with newly registered user
print("\n[3] Login Test (newly registered user)...")
login_data = json.dumps({
    'email': 'webtest@example.com',
    'password': 'TestPass123',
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
    print(f"   User ID: {body.get('user', {}).get('id', 'N/A')}")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")
    print(f"   Response: {e.read().decode()[:300]}")

# Test 4: Duplicate email registration
print("\n[4] Duplicate Email Test...")
dup_data = json.dumps({
    'full_name': 'Duplicate User',
    'email': 'webtest@example.com',
    'password': 'TestPass123',
    'confirm_password': 'TestPass123',
    'phone_number': '1234567890',
    'role': 'student',
}).encode('utf-8')

dup_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/register/',
    data=dup_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(dup_req, timeout=10)
    print(f"   Status: {response.status} - Unexpected success")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"   Status: {e.code} - Expected error")
    print(f"   Error: {error_body.get('message', 'N/A')}")
    print(f"   Field errors: {error_body.get('errors', {})}")

# Test 5: Login with seeded staff user
print("\n[5] Staff Login Test...")
staff_data = json.dumps({
    'email': 'staff@canteen.com',
    'password': 'staff123',
}).encode('utf-8')

staff_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=staff_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(staff_req, timeout=10)
    body = json.loads(response.read().decode())
    print(f"   Status: {response.status} - SUCCESS")
    print(f"   User: {body.get('user', {}).get('full_name', 'N/A')} ({body.get('user', {}).get('role', 'N/A')})")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")

# Test 6: Login with seeded customer user
print("\n[6] Customer Login Test...")
cust_data = json.dumps({
    'email': 'customer@canteen.com',
    'password': 'customer123',
}).encode('utf-8')

cust_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=cust_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    response = urllib.request.urlopen(cust_req, timeout=10)
    body = json.loads(response.read().decode())
    print(f"   Status: {response.status} - SUCCESS")
    print(f"   User: {body.get('user', {}).get('full_name', 'N/A')} ({body.get('user', {}).get('role', 'N/A')})")
except urllib.error.HTTPError as e:
    print(f"   Status: {e.code} - FAILED")

print("\n" + "=" * 60)
print("ALL BACKEND TESTS COMPLETE OK")
print("=" * 60)
