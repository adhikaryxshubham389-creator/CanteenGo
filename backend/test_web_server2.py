import urllib.request

try:
    r = urllib.request.urlopen('http://localhost:8080/', timeout=5)
    html = r.read().decode()
    print(f'Web server: RUNNING - Status: {r.status}')
    print(f'HTML length: {len(html)}')
    if 'flutter' in html.lower():
        print('Flutter app detected in HTML')
    else:
        print('WARNING: Flutter app not detected in HTML')
except Exception as e:
    print(f'Web server: NOT RESPONDING - {e}')
