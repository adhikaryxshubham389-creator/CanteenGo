@echo off
:wait
echo "=== Checking emulator status ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" devices
echo.
echo "If you see 'emulator-5554 offline', wait and check again."
echo "If you see 'emulator-5554 device', the emulator is ready."
echo "Press any key to check again, or Ctrl+C to cancel."
pause
goto wait