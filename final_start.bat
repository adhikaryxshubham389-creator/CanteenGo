@echo off
echo "=== Killing ALL processes ==="
taskkill /F /IM emulator.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM adb.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM qemu* 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM flutter.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM dart.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
timeout /t 5
echo "All processes killed."
echo ""
echo "=== Starting ADB server ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" start-server 2>&1
echo ""
echo "=== Starting Pixel_7 emulator (cold boot) ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -no-snapshot -no-boot-anim -wipe-data
echo ""
echo "Waiting 90 seconds for emulator to boot..."
timeout /t 90
echo ""
echo "=== Checking device ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo ""
echo "=== Running Flutter ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
flutter run -d emulator-5554 2>&1
echo ""
echo "=== Done ==="
pause