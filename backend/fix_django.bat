@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\backend"
echo "Uninstalling current Django..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m pip uninstall -y Django mssql-django
echo "Installing Django 4.2.x and compatible packages..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -m pip install "Django>=4.2,<5.0" "djangorestframework>=3.14,<4.0" "djangorestframework-simplejwt>=5.3,<6.0" "django-cors-headers>=4.3,<5.0"
echo "Done."
