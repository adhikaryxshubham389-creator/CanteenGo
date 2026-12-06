@echo off
echo "=== Cold booting Pixel_7 emulator ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -wipe-data
echo "Emulator starting. Wait for it to fully boot (may take 1-2 minutes)."
echo "Then run: flutter run -d emulator-5554"
pause