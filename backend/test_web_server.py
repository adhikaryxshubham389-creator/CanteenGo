import urllib.request
try:
    r = urllib.request.urlopen('http://localhost:8080/', timeout=5)
    print(f'Web server: RUNNING - Status: {r.status}')
    print(f'Content length: {len(r.read())}')
except Exception as e:
    print(f'Web server: NOT RESPONDING - {e}')
