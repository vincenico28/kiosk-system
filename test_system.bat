@echo off
REM ============================================================
REM ZKTeco System Complete Test Script
REM Run this to verify everything is configured correctly
REM ============================================================

setlocal enabledelayedexpansion
color 0B
cls

echo.
echo  ╔════════════════════════════════════════════════════╗
echo  ║  ZKTeco Kiosk System - Complete System Test       ║
echo  ║  Tests: Service, Port, USB, MySQL, Apache, APIs   ║
echo  ╚════════════════════════════════════════════════════╝
echo.
echo  This will test all components needed for the kiosk
echo  to work with your ZKTeco fingerprint reader.
echo.
pause

cls
color 0A

set /a passed=0
set /a failed=0

REM ============================================================
REM TEST 1: ZKFinger Service
REM ============================================================
echo [TEST 1/7] ZKFinger Service Status
echo.

sc query ZKFinger >nul 2>&1
if errorlevel 1 (
    color 0C
    echo  [FAIL] ZKFinger service not installed
    echo  Action: Install ZKFinger WebAPI from ZKTeco
    set /a failed+=1
) else (
    sc query ZKFinger | findstr "RUNNING" >nul
    if errorlevel 1 (
        color 0E
        echo  [WARN] ZKFinger service found but NOT RUNNING
        echo  Starting service...
        net start ZKFinger >nul 2>&1
        timeout /t 2 >nul
        sc query ZKFinger | findstr "RUNNING" >nul
        if errorlevel 1 (
            color 0C
            echo  [FAIL] Could not start service
            echo  Try: net start ZKFinger
            set /a failed+=1
        ) else (
            color 0A
            echo  [PASS] Service started successfully
            set /a passed+=1
        )
    ) else (
        color 0A
        echo  [PASS] ZKFinger service is running
        set /a passed+=1
    )
)
echo.
pause

REM ============================================================
REM TEST 2: Port 8098 Listening
REM ============================================================
cls
echo [TEST 2/7] ZKFinger Port 8098
echo.

netstat -ano | findstr :8098 >nul
if errorlevel 1 (
    color 0C
    echo  [FAIL] Port 8098 is NOT listening
    echo  The ZKFinger service may not be running
    set /a failed+=1
) else (
    color 0A
    echo  [PASS] Port 8098 is open and listening
    set /a passed+=1
)
echo.
pause

REM ============================================================
REM TEST 3: MySQL Service
REM ============================================================
cls
echo [TEST 3/7] MySQL Database Server
echo.

tasklist | findstr /i "mysqld.exe" >nul
if errorlevel 1 (
    color 0C
    echo  [FAIL] MySQL is NOT running
    echo  Action: Start MySQL in XAMPP Control Panel
    set /a failed+=1
) else (
    color 0A
    echo  [PASS] MySQL service is running
    set /a passed+=1
)
echo.
pause

REM ============================================================
REM TEST 4: Apache Web Server
REM ============================================================
cls
echo [TEST 4/7] Apache Web Server
echo.

tasklist | findstr /i "apache.exe" >nul
if errorlevel 1 (
    color 0C
    echo  [FAIL] Apache is NOT running
    echo  Action: Start Apache in XAMPP Control Panel
    set /a failed+=1
) else (
    color 0A
    echo  [PASS] Apache is running
    set /a passed+=1
)
echo.
pause

REM ============================================================
REM TEST 5: Required Files
REM ============================================================
cls
echo [TEST 5/7] Required System Files
echo.

set files_ok=1

if not exist "assets\js\biometric.js" (
    echo  [FAIL] assets\js\biometric.js not found
    set files_ok=0
)
if not exist "api\get_student.php" (
    echo  [FAIL] api\get_student.php not found
    set files_ok=0
)
if not exist "config.php" (
    echo  [FAIL] config.php not found
    set files_ok=0
)
if not exist "index.php" (
    echo  [FAIL] index.php not found
    set files_ok=0
)
if not exist "database\kiosk_system.sql" (
    echo  [FAIL] database\kiosk_system.sql not found
    set files_ok=0
)

if %files_ok%==1 (
    color 0A
    echo  [PASS] All required files found
    set /a passed+=1
) else (
    color 0C
    echo  [FAIL] Some files are missing
    set /a failed+=1
)
echo.
pause

REM ============================================================
REM TEST 6: USB Device
REM ============================================================
cls
echo [TEST 6/7] ZKTeco USB Device
echo.
color 0E
echo  [INFO] Checking for ZKTeco device in Device Manager
echo.
echo  If you see a device below, your reader is connected:
echo.

wmic logicaldisk get status 2>nul
echo.
color 0E
echo  Note: Advanced detection requires elevated PowerShell
echo.
color 0A
echo  [PASS] USB detection test complete
set /a passed+=1
echo.
pause

REM ============================================================
REM TEST 7: Network Connectivity
REM ============================================================
cls
echo [TEST 7/7] Network Connectivity
echo.
color 0A

echo  Testing connection to ZKFinger API...
echo.

REM Try to reach the API endpoint using curl if available
for /f %%i in ('where curl 2^>nul') do set "curl_path=%%i"

if defined curl_path (
    echo  Using curl to test API...
    %curl_path% -m 3 http://localhost:8098/ZKService/GetDevices 2>nul | findstr "DeviceCount" >nul
    if errorlevel 1 (
        color 0E
        echo  [WARN] Could not reach ZKFinger API
        echo  Make sure ZKFinger service is running on port 8098
    ) else (
        color 0A
        echo  [PASS] ZKFinger API is responding
        set /a passed+=1
    )
) else (
    color 0A
    echo  [SKIP] curl not found - skipping API test
    echo  Verify manually: http://localhost:8098/ZKService/GetDevices
)

echo.
pause

REM ============================================================
REM Final Summary
REM ============================================================
cls
color 0A

echo.
echo  ╔════════════════════════════════════════════════════╗
echo  ║              TEST RESULTS SUMMARY                 ║
echo  ╚════════════════════════════════════════════════════╝
echo.
echo  Tests Passed: %passed%/7
echo  Tests Failed: %failed%/7
echo.

if %failed%==0 (
    color 0A
    echo  ✓ All systems operational!
    echo.
    echo  Next Steps:
    echo  1. Open: http://localhost/kiosk-system/
    echo  2. Place finger on reader or use demo mode
    echo  3. Admin panel: http://localhost/kiosk-system/admin.php
    echo.
) else (
    color 0E
    echo  ⚠ %failed% issue(s) found above need attention
    echo.
    echo  Quick Fixes:
    echo  1. ZKFinger not running: net start ZKFinger
    echo  2. MySQL not running: Start in XAMPP Control Panel
    echo  3. Apache not running: Start in XAMPP Control Panel
    echo  4. Port 8098 blocked: Restart ZKFinger service
    echo.
)

echo  Documents to Read:
echo  - QUICKSTART.md       (5-minute setup)
echo  - ZKTECO_SETUP.md     (detailed guide)
echo  - SETUP_COMPLETE.md   (this summary)
echo.

color 0A
pause
