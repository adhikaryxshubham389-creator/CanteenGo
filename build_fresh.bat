@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Killing all Gradle/Java processes ==="
taskkill /F /IM gradle.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM java.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
echo "Done."
echo ""
echo "=== Cleaning Flutter ==="
flutter clean 2>&1
echo ""
echo "=== Getting dependencies ==="
flutter pub get 2>&1
echo ""
echo "=== Building APK ==="
flutter build apk --debug 2>&1
echo ""
echo "=== Build complete ==="