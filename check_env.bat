@echo off
echo "=== Java Version ==="
"C:\Users\SHUBHAM ADKY\AppData\Local\Microsoft\WindowsApps\python.exe" -c "import subprocess; import sys; result = subprocess.run(['java', '-version'], capture_output=True, text=True); print(result.stderr)" 2>&1 || echo "Checking java via where..."
where java 2>&1
echo ""
echo "=== Flutter Version ==="
cd /d "C:\Users\SHUBHAM ADKY\Downloads\canteengomain"
flutter --version 2>&1
echo ""
echo "=== Pubspec ==="
findstr "name:" pubspec.yaml 2>&1
findstr "version:" pubspec.yaml 2>&1
echo ""
echo "=== Checking Flutter SDK path ==="
type "C:\Users\SHUBHAM ADKY\Downloads\canteengomain\android\local.properties"