@echo off
echo "=== Restarting emulator (cold boot) ==="
echo "Finding emulator..."
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -list-avds 2>&1
echo "---"
echo "If you see an AVD name above, cold boot it with:"
echo "  emulator -avd <AVD_NAME> -wipe-data"
echo "---"
echo "Or use Android Studio Device Manager to cold boot the Pixel 7 emulator."
echo ""
echo "=== After emulator is running, run: ==="
echo "  flutter run -d emulator-5554"
echo ""
pause