@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== Testing Django registration endpoint ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py shell < test_register.py 2>&1
echo "=== Done ==="