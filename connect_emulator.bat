@echo off
echo "=== Checking if emulator window is visible ==="
tasklist | findstr "emulator"
echo "---"
echo "=== Trying to connect to emulator ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" connect emulator-5554 2>&1
echo "---"
echo "=== Checking devices again ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo "---"
echo "Done"
pause