@echo off
taskkill /F /IM python.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
start "DjangoServer" cmd /c "\"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe\" manage.py runserver 0.0.0.0:8000"
echo "Django server restarted."
timeout /t 3
echo "Testing registration..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" test_register_http.py 2>&1
