@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Step 1: Flutter Clean ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\flutter.bat" clean
echo ""
echo "=== Step 2: Flutter Pub Get ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\flutter.bat" pub get
echo ""
echo "=== Step 3: Flutter Build APK ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\flutter.bat" build apk --debug
echo ""
echo "=== Build Complete ==="
pause