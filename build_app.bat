@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Stopping all Gradle/Java processes ==="
taskkill /F /IM gradle.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM java.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
echo "Done stopping daemons."
echo ""
echo "=== Building Flutter APK ==="
flutter build apk --debug 2>&1
echo ""
echo "=== Build complete ==="