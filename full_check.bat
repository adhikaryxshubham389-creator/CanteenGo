@echo off
echo "=== Restarting ADB server ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" kill-server 2>&1
timeout /t 2
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" start-server 2>&1
echo "---"
echo "=== Checking devices ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo "---"
echo "=== Checking if emulator process is running ==="
tasklist | findstr "emulator"
echo "---"
echo "Done"
pause