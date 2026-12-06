@echo off
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
echo "=== Checking Java availability ==="
"C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\dart.bat" --version 2>&1
echo ""
echo "=== Checking for any Java on system ==="
where java 2>&1
echo ""
echo "=== Checking for javac ==="
where javac 2>&1
echo ""
echo "=== Checking Flutter's embedded tools ==="
dir "C:\Users\SHUBHAM ADKY\Downloads\flutter new\bin\cache\dart-sdk\bin\" 2>&1 | head -20