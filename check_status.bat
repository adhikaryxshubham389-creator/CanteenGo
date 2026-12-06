@echo off
echo "=== Checking device status ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo "---"
echo "=== Checking emulator process ==="
tasklist | findstr "emulator"
echo "---"
echo "Done"
pause