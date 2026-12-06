@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== Seeding initial data ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" manage.py shell < seed.py 2>&1
echo "=== Done ==="
pause