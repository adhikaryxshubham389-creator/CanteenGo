@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
taskkill /F /IM gradle.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
taskkill /F /IM java.exe 2>&1 | findstr /V "ERROR:" | findstr /V "not found"
echo "Killed daemons. Starting Flutter..."
flutter run -d emulator-5554 2>&1
