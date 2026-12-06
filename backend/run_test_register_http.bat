@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== Testing Django registration via HTTP ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" test_register_http.py 2>&1
echo "=== Done ==="