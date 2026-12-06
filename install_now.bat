@echo off
echo "=== Checking device ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices 2>&1
echo "---"
echo "=== Uninstalling old app ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" uninstall com.example.canteengomain 2>&1
echo "---"
echo "=== Installing APK ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" install "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\build\app\outputs\flutter-apk\app-debug.apk" 2>&1
echo "---"
echo "=== Launching app ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" shell am start -n com.example.canteengomain/com.example.canteengomain.MainActivity 2>&1
echo ""
echo "=== Done ==="
pause