@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== makemigrations ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py makemigrations 2>&1
echo "=== migrate ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py migrate 2>&1
echo "=== Done ==="
pause