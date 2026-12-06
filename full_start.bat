@echo off
echo "=== Step 1: Kill everything ==="
taskkill /F /IM emulator.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM adb.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM qemu* 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
timeout /t 5
echo "=== Step 2: Start ADB ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" start-server 2>&1
echo "=== Step 3: Start emulator ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -no-snapshot
echo "=== Step 4: Wait 120 seconds for boot ==="
timeout /t 120
echo "=== Step 5: Check device ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo ""
echo "=== If device shows, run Flutter ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
flutter run -d emulator-5554 2>&1
pause