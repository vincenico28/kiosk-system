# ============================================================
# ZKTeco Diagnostic Script for PowerShell
# Run as Administrator
# ============================================================

param(
    [switch]$Verbose = $false,
    [switch]$RestartService = $false
)

function Write-Status {
    param([string]$Message, [string]$Status)
    
    $statusColor = @{
        "OK"    = "Green"
        "WARN"  = "Yellow"
        "ERROR" = "Red"
    }
    
    Write-Host "[$Status]" -ForegroundColor $statusColor[$Status] -NoNewline
    Write-Host " $Message"
}

function Check-ServiceStatus {
    $service = Get-Service -Name "*ZKFinger*" -ErrorAction SilentlyContinue
    
    if (-not $service) {
        Write-Status "ZKFinger service NOT installed" "ERROR"
        return $false
    }
    
    if ($service.Status -eq "Running") {
        Write-Status "ZKFinger service is running" "OK"
        return $true
    } else {
        Write-Status "ZKFinger service is stopped" "WARN"
        if ($RestartService) {
            Write-Host "   Starting service..."
            Start-Service -Name $service.Name -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            if ((Get-Service -Name $service.Name).Status -eq "Running") {
                Write-Status "ZKFinger service started successfully" "OK"
                return $true
            }
        }
        return $false
    }
}

function Check-Port {
    $port = 8098
    $listening = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
    
    if ($listening) {
        Write-Status "Port $port is listening" "OK"
        return $true
    } else {
        Write-Status "Port $port is NOT listening" "WARN"
        return $false
    }
}

function Check-USBDevice {
    $zkDevice = Get-PnpDevice | Where-Object {
        $_.Name -like "*ZK*" -or 
        $_.Description -like "*ZK*" -or 
        $_.Manufacturer -like "*ZK*"
    }
    
    if ($zkDevice) {
        Write-Status "ZKTeco USB device found: $($zkDevice.Name)" "OK"
        if ($Verbose) {
            $zkDevice | Format-Table -AutoSize
        }
        return $true
    } else {
        Write-Status "ZKTeco USB device NOT detected" "WARN"
        Write-Host "   Check Device Manager: devmgmt.msc"
        Write-Host "   Look under: Universal Serial Bus controllers"
        return $false
    }
}

function Check-MySQL {
    $mysql = Get-Process -Name "mysqld" -ErrorAction SilentlyContinue
    
    if ($mysql) {
        Write-Status "MySQL is running (PID: $($mysql.Id))" "OK"
        return $true
    } else {
        Write-Status "MySQL is NOT running" "WARN"
        Write-Host "   Action: Start MySQL in XAMPP Control Panel"
        return $false
    }
}

function Check-Apache {
    $apache = Get-Process -Name "apache" -ErrorAction SilentlyContinue
    
    if ($apache) {
        Write-Status "Apache is running (PID: $($apache.Id))" "OK"
        return $true
    } else {
        Write-Status "Apache is NOT running" "WARN"
        Write-Host "   Action: Start Apache in XAMPP Control Panel"
        return $false
    }
}

function Test-ZKTecoBridge {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8098/ZKService/GetDevices" `
                                    -TimeoutSec 5 `
                                    -ErrorAction Stop
        
        Write-Status "ZKTeco bridge is accessible" "OK"
        if ($Verbose) {
            Write-Host "   Response: $($response.Content)"
        }
        return $true
    } catch {
        Write-Status "Cannot connect to ZKTeco bridge at localhost:8098" "WARN"
        Write-Host "   Error: $($_.Exception.Message)"
        return $false
    }
}

# ============================================================
# Main Diagnostic Flow
# ============================================================

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " ZKTeco Fingerprint Diagnostic Report" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check admin privileges
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Status "This script should be run as Administrator for full diagnostics" "WARN"
    Write-Host ""
}

# Run all checks
Write-Host "Running diagnostics..." -ForegroundColor Gray
Write-Host ""

$results = @{
    Service = Check-ServiceStatus
    Port    = Check-Port
    USB     = Check-USBDevice
    MySQL   = Check-MySQL
    Apache  = Check-Apache
    Bridge  = Test-ZKTecoBridge
}

# Summary
Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

$passCount = ($results.Values | Measure-Object -Sum).Sum
$totalCount = $results.Count

Write-Host "Passed: $passCount/$totalCount checks" -ForegroundColor $(if($passCount -eq $totalCount) {"Green"} else {"Yellow"})
Write-Host ""

if ($passCount -eq $totalCount) {
    Write-Host "✓ Your system is ready for ZKTeco integration!" -ForegroundColor Green
} else {
    Write-Host "⚠ Some checks failed. Review warnings above." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Gray
Write-Host "1. Open http://localhost/kiosk-system/index.php in browser"
Write-Host "2. If sensor is connected, place finger on reader"
Write-Host "3. If sensor not connected, demo mode will activate"
Write-Host "4. System will recognize enrolled students"
Write-Host ""

Write-Host "Commands:" -ForegroundColor Gray
Write-Host "  Restart ZKFinger: net stop ZKFinger && net start ZKFinger"
Write-Host "  View services:    powershell -Command 'Get-Service -Name *ZK* | Format-Table'"
Write-Host ""
