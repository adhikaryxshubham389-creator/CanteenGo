import urllib.request
import json

print("=" * 60)
print("CANTEENGO - COMPLETE END-TO-END TEST")
print("=" * 60)

# Test 1: Register a new user
print("\n[TEST 1] Register new user...")
reg_data = json.dumps({
    'full_name': 'Test User',
    'email': 'freshuser@example.com',
    'password': 'TestPass123',
    'confirm_password': 'TestPass123',
    'phone_number': '1234567890',
    'role': 'student',
}).encode('utf-8')

reg_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/register/',
    data=reg_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    reg_response = urllib.request.urlopen(reg_req, timeout=10)
    reg_body = json.loads(reg_response.read().decode())
    print(f"  Status: {reg_response.status} - SUCCESS")
    print(f"  Access Token: {reg_body.get('access', 'N/A')[:50]}...")
    print(f"  Refresh Token: {reg_body.get('refresh', 'N/A')[:50]}...")
    print(f"  User: {reg_body.get('user', {})}")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"  Status: {e.code} - FAILED")
    print(f"  Message: {error_body.get('message', 'Unknown error')}")
    print(f"  Errors: {error_body.get('errors', {})}")
    reg_body = None

# Test 2: Login with the newly registered user
print("\n[TEST 2] Login with newly registered user...")
login_data = json.dumps({
    'email': 'freshuser@example.com',
    'password': 'TestPass123',
}).encode('utf-8')

login_req = urllib.request.Request(
    'http://127.0.0.1:8000/api/auth/login/',
    data=login_data,
    headers={'Content-Type': 'application/json'},
    method='POST'
)

try:
    login_response = urllib.request.urlopen(login_req, timeout=10)
    login_body = json.loads(login_response.read().decode())
    print(f"  Status: {login_response.status} - SUCCESS")
    print(f"  Access Token: {login_body.get('access', 'N/A')[:50]}...")
    print(f"  User: {login_body.get('user', {})}")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"  Status: {e.code} - FAILED")
    print(f"  Message: {error_body.get('message', 'Unknown error')}")

# Test 3: Try registering with existing email (should show 400 with field error)
print("\n[TEST 3] Register with existing email (should show field error)...")
dup_data = json.dumps({
    'full_name': 'Duplicate User',
    'email': 'freshuser@example.com',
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
    dup_response = urllib.request.urlopen(dup_req, timeout=10)
    print(f"  Status: {dup_response.status} - Unexpected success")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"  Status: {e.code} - Expected (duplicate email)")
    print(f"  Message: {error_body.get('message', 'Unknown error')}")
    print(f"  Errors: {error_body.get('errors', {})}")

# Test 4: Login with seeded staff user
print("\n[TEST 4] Login with seeded staff user...")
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
    staff_response = urllib.request.urlopen(staff_req, timeout=10)
    staff_body = json.loads(staff_response.read().decode())
    print(f"  Status: {staff_response.status} - SUCCESS")
    print(f"  User: {staff_body.get('user', {})}")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"  Status: {e.code} - FAILED")
    print(f"  Message: {error_body.get('message', 'Unknown error')}")

# Test 5: Login with seeded customer user
print("\n[TEST 5] Login with seeded customer user...")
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
    cust_response = urllib.request.urlopen(cust_req, timeout=10)
    cust_body = json.loads(cust_response.read().decode())
    print(f"  Status: {cust_response.status} - SUCCESS")
    print(f"  User: {cust_body.get('user', {})}")
except urllib.error.HTTPError as e:
    error_body = json.loads(e.read().decode())
    print(f"  Status: {e.code} - FAILED")
    print(f"  Message: {error_body.get('message', 'Unknown error')}")

print("\n" + "=" * 60)
print("ALL BACKEND TESTS COMPLETE")
print("=" * 60)
