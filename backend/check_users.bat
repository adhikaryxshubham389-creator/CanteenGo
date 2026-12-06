@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py shell < check_users.py 2>&1
echo "=== Done ==="
pause