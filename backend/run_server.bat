@echo off
cd /d "%~dp0"
echo Applying database migrations...
python manage.py migrate
if errorlevel 1 (
  echo Migration failed. Check Python dependencies and database settings.
  pause
  exit /b 1
)
echo Starting CanteenGo Django API on 0.0.0.0:8000...
python manage.py runserver 0.0.0.0:8000
pause
