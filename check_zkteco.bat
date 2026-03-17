@echo off
REM ============================================================
REM ZKTeco Fingerprint Reader - Diagnostic Script
REM Run this with Administrator privileges
REM ============================================================

setlocal enabledelayedexpansion
color 0A
cls

echo.
echo  ====================================================
echo   ZKTeco Fingerprint Reader Diagnostic Tool
echo  ====================================================
echo.

REM Check if running as Administrator
openfiles >nul 2>&1
if errorlevel 1 (
    color 0C
    echo [ERROR] This script requires Administrator privileges!
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

color 0A

REM Test 1: Check ZKFinger Service Status
echo [1/6] Checking ZKFinger Service Status...
echo.
sc query | findstr /i "zkfinger" >nul
if errorlevel 1 (
    color 0C
    echo [X] ZKFinger service NOT FOUND
    echo    Action: Install ZKFinger WebAPI Service
    echo.
) else (
    color 0A
    echo [OK] ZKFinger service found
    sc query ZKFinger | findstr "STATE"
    echo.
)

REM Test 2: Check if Service is Running
echo [2/6] Checking if Service is Running...
echo.
sc query ZKFinger | findstr "RUNNING" >nul
if errorlevel 1 (
    color 0C
    echo [X] Service is NOT running
    echo    Starting service...
    net start ZKFinger 2>nul
    if errorlevel 1 (
        echo    Failed to start. Try: sc start ZKFinger
    ) else (
        color 0A
        echo [OK] Service started successfully
    )
) else (
    color 0A
    echo [OK] ZKFinger service is RUNNING
)
echo.

REM Test 3: Check Port 8098
echo [3/6] Checking if Port 8098 is Open...
echo.
netstat -ano | findstr :8098 >nul
if errorlevel 1 (
    color 0C
    echo [X] Port 8098 is NOT listening
    echo    Action: Verify ZKFinger service is running properly
) else (
    color 0A
    echo [OK] Port 8098 is listening
    netstat -ano | findstr :8098
)
echo.

REM Test 4: Check USB Device
echo [4/6] Checking for ZKTeco USB Device...
echo.
wmic logicaldisk get status 2>nul
REM Advanced check using PowerShell
powershell -Command "Get-PnpDevice | Where-Object {$_.Name -like '*ZK*' -or $_.Description -like '*ZK*' -or $_.Manufacturer -like '*ZK*'} | Select-Object Name, Status" 2>nul
if errorlevel 1 (
    color 0C
    echo [X] No ZKTeco device detected via PowerShell
) else (
    color 0A
    echo [OK] Check output above for ZKTeco device
)
echo.

REM Test 5: Check MySQL Connection
echo [5/6] Checking MySQL Database...
echo.
tasklist /FI "IMAGENAME eq mysqld.exe" 2>NUL | find /I /N "mysqld.exe">NUL
if errorlevel 1 (
    color 0C
    echo [X] MySQL is NOT running
    echo    Action: Start MySQL in XAMPP Control Panel
) else (
    color 0A
    echo [OK] MySQL service is running
)
echo.

REM Test 6: Check PHP/Apache
echo [6/6] Checking Apache/PHP...
echo.
tasklist /FI "IMAGENAME eq apache.exe" 2>NUL | find /I /N "apache.exe">NUL
if errorlevel 1 (
    color 0C
    echo [X] Apache is NOT running
    echo    Action: Start Apache in XAMPP Control Panel
) else (
    color 0A
    echo [OK] Apache is running
)
echo.

REM Summary
color 0A
echo  ====================================================
echo   Diagnostic Complete
echo  ====================================================
echo.
echo  Next Steps:
echo  1. Ensure all [OK] checks are passing
echo  2. Fix any [X] issues by following the actions
echo  3. Open browser: http://localhost:8098/ZKService/GetDevices
echo  4. You should see your ZKTeco device listed
echo.
echo  Quick Commands:
echo  - Start ZKFinger:  net start ZKFinger
echo  - Stop ZKFinger:   net stop ZKFinger
echo  - Restart ZKFinger: net stop ZKFinger && net start ZKFinger
echo.

pause
