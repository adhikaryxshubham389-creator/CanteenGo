@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "=== Uninstalling current Django ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m pip uninstall -y Django mssql-django 2>&1
echo "=== Installing Django 4.2.x ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m pip install "Django>=4.2,<5.0" "djangorestframework>=3.14,<4.0" "djangorestframework-simplejwt>=5.3,<6.0" "django-cors-headers>=4.3,<5.0" 2>&1
echo "=== Django version ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -c "import django; print(django.VERSION)" 2>&1
echo "=== Done ==="
pause