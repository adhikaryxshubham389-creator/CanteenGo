@echo off
echo "=== Killing ALL emulator/ADB processes ==="
taskkill /F /IM emulator.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM adb.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM qemu* 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
timeout /t 5
echo "=== Starting fresh emulator ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -no-snapshot -no-boot-anim
echo "Emulator launched. Waiting 90 seconds for full boot..."
timeout /t 90
echo "---"
echo "=== Checking devices ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo "---"
echo "If you see 'emulator-5554 device', run: flutter run -d emulator-5554"
echo "If you see nothing, the emulator is still booting - wait more."
pause