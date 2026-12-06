@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Flutter Pub Get ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\flutter.bat" pub get
echo ""
echo "=== Flutter Build APK ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\flutter.bat" build apk --debug