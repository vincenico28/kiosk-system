#!/bin/bash
# ZKTeco Configuration Validator
# Run this to verify all components are properly configured
# Usage: bash validate_config.sh

echo "=========================================="
echo " ZKTeco Configuration Validator"
echo "=========================================="
echo ""

# Check PHP files exist
echo "Checking required files..."
files=(
    "assets/js/biometric.js"
    "api/get_student.php"
    "config.php"
    "enroll.php"
    "index.php"
    "kiosk.php"
    "admin.php"
    "confirm.php"
    "database/kiosk_system.sql"
)

missing=0
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "✓ $file"
    else
        echo "✗ $file (MISSING)"
        ((missing++))
    fi
done

if [ $missing -eq 0 ]; then
    echo ""
    echo "✓ All required files found!"
else
    echo ""
    echo "✗ $missing files missing!"
fi

echo ""
echo "Checking biometric.js configuration..."

# Check ZKTeco service URL in biometric.js
if grep -q "ZK_SERVICE_URL = 'http://localhost:8098'" assets/js/biometric.js; then
    echo "✓ ZKTeco service URL configured correctly (localhost:8098)"
else
    echo "⚠ Check ZKTeco service URL in biometric.js"
fi

# Check timeout value
if grep -q "ZK_TIMEOUT_MS.*15000" assets/js/biometric.js; then
    echo "✓ Timeout configured (15000ms)"
else
    echo "⚠ Check timeout value in biometric.js"
fi

echo ""
echo "Checking database schema..."

if grep -q "CREATE TABLE.*students" database/kiosk_system.sql; then
    echo "✓ Students table schema found"
fi

if grep -q "fingerprint_id" database/kiosk_system.sql; then
    echo "✓ Fingerprint column found in schema"
fi

if grep -q "CREATE TABLE.*requests" database/kiosk_system.sql; then
    echo "✓ Requests table schema found"
fi

echo ""
echo "=========================================="
echo " Configuration check complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Install ZKFinger WebAPI Service"
echo "2. Start XAMPP (Apache + MySQL)"
echo "3. Import database/kiosk_system.sql via phpMyAdmin"
echo "4. Open http://localhost/kiosk-system/index.php"
echo ""
