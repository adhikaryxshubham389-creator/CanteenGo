import urllib.request
try:
    r = urllib.request.urlopen('http://127.0.0.1:8000/api/categories/', timeout=3)
    print('Server running')
except Exception as e:
    print(f'Server not running: {e}')
