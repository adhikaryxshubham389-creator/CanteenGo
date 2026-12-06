@echo off
echo "=== Starting Pixel_7 emulator ==="
echo "Launching emulator..."
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7
echo "Launched. Waiting 60 seconds for boot..."
timeout /t 60
echo "---"
echo "=== Checking devices ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo "---"
echo "=== Checking emulator process ==="
tasklist | findstr "emulator"
echo "---"
echo "Done"
pause