@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "Stopping Gradle daemons..."
"C:\Program Files\Android\Android Studio\gradle\bin\gradle.bat" --stop 2>&1 || echo "Gradle stop failed or not found"
echo "Flutter clean..."
flutter clean 2>&1
echo "Getting dependencies..."
flutter pub get 2>&1
echo "Running Flutter on emulator..."
flutter run -d emulator-5554 2>&1
