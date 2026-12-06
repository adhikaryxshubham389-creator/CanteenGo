@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Killing all processes ==="
taskkill /F /IM flutter.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM dart.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM gradle.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM java.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
echo "Done."
echo ""
echo "=== Running Flutter with increased memory ==="
set GRADLE_OPTS=-Dorg.gradle.jvmargs="-Xmx4096m -XX:MaxMetaspaceSize=1024m --enable-native-access=ALL-UNNAMED"
flutter run -d emulator-5554 2>&1
echo ""
echo "=== Done ==="
pause