@echo off
echo "=== Restarting ADB server ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" kill-server 2>&1
timeout /t 3
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" start-server 2>&1
echo "---"
echo "=== Checking devices ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices 2>&1
echo "---"
echo "=== Installing APK ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" install -r "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\build\app\outputs\flutter-apk\app-debug.apk" 2>&1
echo "---"
echo "=== Launching app ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" shell am start -n com.example.canteengomain/com.example.canteengomain.MainActivity 2>&1
echo ""
echo "=== Done ==="
pause