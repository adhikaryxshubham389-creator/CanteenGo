@echo off
taskkill /F /IM python.exe 2>&1 | findstr /S "SUCCESS" | findstr /V "not found"
echo "Done killing python"
echo "Starting web server..."
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain/build/web"
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m http.server 8080
echo "Web server starting on port 8080..."
timeout /t 5
echo "Testing web server..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" test_web_server2.py
pause