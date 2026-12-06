@echo off
echo "=== Killing all processes ==="
taskkill /F /IM flutter.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM dart.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM python.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM chrome.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM msedge.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
timeout /t 3
echo "All processes killed."
echo ""
echo "=== Starting Python HTTP server for web build ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain/build/web"
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m http.server 8080
echo "Web server starting on port 8080..."
timeout /t 3
echo ""
echo "=== Testing web server ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain/backend"
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" test_web_server2.py
echo ""
echo "=== Open http://localhost:8080 in your browser to test the app ==="
pause