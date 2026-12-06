@echo off
echo "=== Checking Java ==="
where java 2>&1
java -version 2>&1
echo ""
echo "=== Checking Flutter Java ==="
dir "C:\Users\SHUBHAM ADKY\Downloads\flutter new\jre" 2>&1
echo ""
echo "=== Checking Android Studio Java ==="
dir "C:\Program Files\Android\Android Studio\jbr" 2>&1 | findstr /i "version"
echo ""
echo "=== Flutter Doctor ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
flutter doctor 2>&1