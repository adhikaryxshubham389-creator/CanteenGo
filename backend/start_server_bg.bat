@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
start "DjangoServer" cmd /c "\"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe\" manage.py runserver 0.0.0.0:8000"
echo "Django server started in background."