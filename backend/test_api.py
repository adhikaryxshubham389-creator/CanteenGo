import urllib.request
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=5)
    print('API is running:', r.read().decode()[:200])
except Exception as e:
    print(f'API not responding: {e}')
