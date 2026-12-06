import urllib.request
import json

print("=" * 60)
print("CANTEENGO - COMPLETE BACKEND CHECK")
print("=" * 60)

# Test 1: Django server
print("\n[1] Django Server Check...")
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    print(f"   Status: {r.status} - RUNNING OK")
except Exception as e:
    print(f"   Status: NOT RUNNING - {e}")

# Test 2: Categories endpoint
print("\n[2] Categories Endpoint...")
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    data = json.loads(r.read().decode())
    print(f"   Status: {r.status} - SUCCESS")
    print(f"   Categories count: {len(data)}")
    for cat in data:
        print(f"     - {cat['name']} (id: {cat['id']})")
except Exception as e:
    print(f"   Status: FAILED - {e}")

# Test 3: Foods endpoint
print("\n[3] Foods Endpoint...")
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/foods/', timeout=5)
    data = json.loads(r.read().decode())
    print(f"   Status: {r.status} - SUCCESS")
    print(f"   Foods count: {len(data)}")
    for food in data:
        print(f"     - {food['name']} (id: {food['id']}, price: {food['price']}, category: {food.get('category_name', 'N/A')}, available: {food.get('is_available', 'N/A')})")
except Exception as e:
    print(f"   Status: FAILED - {e}")

print("\n" + "=" * 60)
print("BACKEND CHECK COMPLETE")
print("=" * 60)
