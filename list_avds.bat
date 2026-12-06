@echo off
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -list-avds
echo.
echo "=== To cold boot the Pixel 7 emulator ==="
echo "Run: emulator -avd <AVD_NAME> -wipe-data"
echo "Example: emulator -avd Pixel_7_API_37 -wipe-data"
echo ""
echo "After emulator is running, run: flutter run -d emulator-5554"
pause