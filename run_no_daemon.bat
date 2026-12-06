@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Killing all Gradle/Java processes ==="
taskkill /F /IM gradle.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM java.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
echo "Done."
echo ""
echo "=== Running Flutter with --no-daemon ==="
flutter run -d emulator-5554 --no-daemon 2>&1
echo ""
echo "=== Done ==="