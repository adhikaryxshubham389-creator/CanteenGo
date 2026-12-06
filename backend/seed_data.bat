@echo off
cd /d "%~dp0"
echo Seeding CanteenGo Nepalese menu data...
python manage.py seed_data
if errorlevel 1 pause
