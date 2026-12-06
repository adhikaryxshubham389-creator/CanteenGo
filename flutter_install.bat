@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Killing ADB server ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" kill-server 2>&1
timeout /t 5
echo "=== Starting ADB server ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" start-server 2>&1
echo "---"
echo "=== Checking device ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices 2>&1
echo "---"
echo "=== Installing via Flutter ==="
flutter install 2>&1
echo ""
echo "=== Done ==="
pause