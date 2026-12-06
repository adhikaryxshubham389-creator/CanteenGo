@echo off
echo "=== Killing ADB ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" kill-server 2>&1
timeout /t 2
echo "=== Stopping emulator ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s emulator-5554 emu kill 2>&1
timeout /t 3
echo "=== Cold booting Pixel_7 ==="
start "" "C:\Users\SHUBHAM ADKY\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd Pixel_7 -wipe-data -no-snapshot
echo "Emulator starting. Wait 2 minutes for full boot."
echo "Then check with: adb devices"
pause