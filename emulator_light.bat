@echo off
echo "=== Killing all processes ==="
taskkill /F /IM emulator.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM adb.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM qemu* 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
timeout /t 3
echo "=== Starting emulator with low-RAM settings ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -no-snapshot -no-boot-anim -gpu swiftshader_indirect -memory 2048 -partition-size 2048
echo "Emulator starting. Waiting 120 seconds..."
timeout /t 120
echo "=== Checking device ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo ""
echo "=== If device shows, run: ==="
echo "cd C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "flutter run -d emulator-5554"
pause