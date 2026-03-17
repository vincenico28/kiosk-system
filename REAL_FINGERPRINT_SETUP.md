# Real Fingerprint Integration with FPSensor SDK

## How It Works

Your system now connects to the **ZKTeco FPSensor SDK** via a **PHP-COM bridge** instead of an HTTP service:

```
Fingerprint Reader (USB)
    ↓
biokey.ocx (ActiveX Control)
    ↓
PHP-COM Extension (fingerprint_capture.php)
    ↓
biometric.js (JavaScript frontend)
    ↓
Browser (Kiosk UI)
```

---

## Setup: Enable PHP COM Extension

### Step 1: Find Your php.ini

XAMPP typically has it here:
```
C:\xampp\php\php.ini
```

### Step 2: Enable COM Extension

1. Open `php.ini` in a text editor
2. Search for: `;extension=php_com_dotnet` (should be around line 900-910)
3. **Remove the semicolon** to uncomment it:
   ```
   extension=php_com_dotnet
   ```

   Should look like:
   ```ini
   ;extension=php_curl
   ;extension=php_ftp
   extension=php_com_dotnet
   ;extension=php_fileinfo
   ```

4. **Save the file** (`Ctrl+S`)

### Step 3: Restart Apache in XAMPP

1. Open XAMPP Control Panel
2. Click **Stop** for Apache
3. Wait 2 seconds
4. Click **Start** for Apache

---

## Verify COM is Enabled

Run this in your browser to test:
```
http://localhost/kiosk-system/test_com.php
```

**Expected output:**
```
✓ PHP COM Extension is enabled
✓ FPSensor biokey.ocx is accessible
✓ Ready for fingerprint capture
```

---

## Test Fingerprint Capture

### Method 1: Via Kiosk UI
1. Open: `http://localhost/kiosk-system/`
2. Click the fingerprint icon
3. Place your finger on the USB reader
4. System captures and matches against database

### Method 2: Direct API Test
```bash
curl -X POST http://localhost/kiosk-system/api/fingerprint_capture.php \
  -d "action=capture&timeout=15000"
```

---

## Troubleshooting

### "COM interface not available"
- [ ] php.ini: Did you uncomment `extension=php_com_dotnet`?
- [ ] Apache: Did you restart after editing php.ini?
- [ ] PHP Version: COM only works on Windows with PHP 7.0+

### "Device not ready" / "Init failed"
- [ ] Is the fingerprint reader connected to USB?
- [ ] Try unplugging and replugging the reader
- [ ] Check Device Manager (`devmgmt.msc`) to verify it's detected

### "Sensor not detected" in browser
- [ ] Check browser console: F12 → Console
- [ ] COM might be disabled still (clear browser cache)
- [ ] Run test: `http://localhost/kiosk-system/test_com.php`

---

## Files Modified

| File | Changes |
|------|---------|
| `api/fingerprint_capture.php` | NEW - PHP-COM bridge to biokey.ocx |
| `assets/js/biometric.js` | Updated to call PHP endpoint instead of HTTP |
| `test_com.php` | NEW - Diagnostic test for COM availability |

---

## API Endpoints

Your system now has these API actions:

### Get Devices
```bash
POST api/fingerprint_capture.php
action=getDevices
```

### Capture Fingerprint
```bash
POST api/fingerprint_capture.php
action=capture
timeout=15000  # milliseconds
```

### Verify Fingerprint
```bash
POST api/fingerprint_capture.php
action=verify
referenceTemplate=<template_data>
```

---

## What To Do Next

1. ✅ Enable COM in php.ini
2. ✅ Restart Apache
3. ✅ Test with: `http://localhost/kiosk-system/test_com.php`
4. ✅ Open kiosk: `http://localhost/kiosk-system/`
5. ✅ Try fingerprint enrollment or login

---

## Fallback to Demo Mode

If COM/FPSensor isn't available, the system **automatically switches to demo mode**. No data loss, full functionality with sample students.

**You can always use demo mode** while getting COM set up properly.

---

**Support:**
- ZKTeco Documentation: Check your FPSensor SDK docs for biokey.ocx usage
- PHP COM: https://www.php.net/manual/en/class.com.php
- XAMPP Help: https://www.apachefriends.org/
