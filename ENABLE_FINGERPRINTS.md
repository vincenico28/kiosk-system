# ⚡ Enable Real Fingerprint Integration (5 Minutes)

Your system is now configured to use the **FPSensor SDK via PHP-COM**. Just need to enable one thing in PHP.

---

## Step 1: Enable COM Extension (2 min)

### Find php.ini
```
C:\xampp\php\php.ini
```

### Edit the File
1. Open with any text editor (Notepad, VS Code, etc.)
2. Press `Ctrl+F` to find
3. Search for: `php_com_dotnet`
4. You'll find a line like this:
   ```
   ;extension=php_com_dotnet
   ```

5. **Remove the semicolon** to uncomment it:
   ```
   extension=php_com_dotnet
   ```

6. **Save** (`Ctrl+S`)

---

## Step 2: Restart Apache (2 min)

1. Open **XAMPP Control Panel**
2. Find Apache in the list
3. Click **Stop** (wait for it to stop)
4. Wait 2 seconds
5. Click **Start**

---

## Step 3: Test COM is Working (1 min)

Open your browser and visit:
```
http://localhost/kiosk-system/test_com.php
```

You should see:
- ✓ PHP COM Extension
- ✓ FPSensor biokey.ocx
- ✓ FPSensor SDK Installation

If all show ✓, you're ready! 🎉

---

## Step 4: Test Your Fingerprint Reader

1. **Connect the USB reader** to your computer
2. Open: `http://localhost/kiosk-system/`
3. Click the **fingerprint icon**
4. **Place your finger** firmly on the reader for 2-3 seconds
5. ✓ System captures and verifies against database

---

## Troubleshooting

### "php_com_dotnet not found" in php.ini
- ✓ Correct: Open XAMPP version (comes with COM)
- ✗ If using standalone PHP: Download PHP from official source with COM

### Test still shows "✗ COM Extension"
- Check: Did you save php.ini after editing?
- Check: Did you restart Apache (not just refresh browser)?
- Try: Clear browser cache (`Ctrl+Shift+Delete`)

### "biokey.ocx not found" error
- Device not connected? Plug reader to USB
- Drivers not installed? Re-install FPSensor SDK
- Run diagnostic: `test_com.php` again

---

## What Changed

| Area | Change |
|------|--------|
| `api/fingerprint_capture.php` | NEW - PHP-COM bridge to FPSensor SDK |
| `assets/js/biometric.js` | Updated to use PHP endpoint |
| `test_com.php` | NEW - Diagnostics tool |

---

## How It Works Now

```
Finger on Reader USB
         ↓
    biokey.ocx (ActiveX)
         ↓
   api/fingerprint_capture.php (PHP-COM)
         ↓
    biometric.js (JavaScript)
         ↓
  Database lookup & matching
         ↓
   Kiosk displays result
```

---

**Done!** You can now use real fingerprints. Test immediately at:
### 🔗 http://localhost/kiosk-system/
