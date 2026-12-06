@echo off
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" shell pm list packages | findstr canteengomain
echo.
echo "=== Checking if app is running ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" shell dumpsys activity activities | findstr "canteengomain/MainActivity"