@echo off
echo "=== Rebooting emulator ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s emulator-5554 reboot 2>&1
echo "Waiting 30 seconds for reboot..."
timeout /t 30
echo "Checking device..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices 2>&1
pause