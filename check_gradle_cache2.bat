@echo off
echo "=== Checking for cached Gradle distributions ==="
dir "C:\Users\SHUBHAM ADKY\.gradle\wrapper\dists\" 2>&1
echo ""
echo "=== Checking for any cached Gradle ==="
dir "C:\Users\SHUBHAM ADKY\.gradle\wrapper\dists\gradle-*" 2>&1