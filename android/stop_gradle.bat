@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain/android"
echo "Stopping Gradle daemon..."
gradlew.bat --stop 2>&1
echo "Done. Now run: flutter run -d emulator-5554"
pause