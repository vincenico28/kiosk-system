# ⚡ ZKTeco Quick Start Guide (5 minutes)

## What You Need

✓ ZKTeco USB Fingerprint Reader (ZK4500, SLK20R, etc.)
✓ XAMPP installed with Apache + MySQL running
✓ This kiosk system in `C:\xampp\htdocs\kiosk-system\`

---

## Step 1: Install & Start ZKFinger Service (2 min)

### Download & Install
1. Download **ZKFinger WebAPI** from ZKTeco website
2. Run the installer (default settings fine)
3. Service will auto-start → check via **Services** (Win + R → `services.msc`)

### For Quick Restart (if service stops)
```powershell
net stop ZKFinger
net start ZKFinger
```

Or run the diagnostic:
```powershell
C:\xampp\htdocs\kiosk-system\check_zkteco.ps1
```

---

## Step 2: Connect Your Fingerprint Reader (1 min)

1. Plug USB cable into computer (use USB 2.0 port if available)
2. Windows will detect device
3. **Optional:** Verify in Device Manager (Win + R → `devmgmt.msc`)
   - Look for ZKTeco device under "USB controllers"

---

## Step 3: Start XAMPP (1 min)

1. Open **XAMPP Control Panel**
2. Click **Start** for:
   - ✓ Apache
   - ✓ MySQL

---

## Step 4: Test Connection (1 min)

Open your browser to one of these:

**Test 1 - Device Detection:**
```
http://localhost:8098/ZKService/GetDevices
```
Should return JSON with your reader listed

**Test 2 - Kiosk System:**
```
http://localhost/kiosk-system/index.php
```
- If reader connected → place finger on sensor
- If not connected → click fingerprint to demo

---

## Done! You're Live 🎉

Your kiosk system now has:

✓ **Student enrollment** — Admin panel at `/admin.php`
✓ **Fingerprint login** — Main kiosk at `/index.php`  
✓ **Service queue** — Queue management at `/kiosk.php`
✓ **Admin dashboard** — Real-time status at `/admin.php`

---

## Common Issues & Quick Fixes

| Issue | Fix |
|-------|-----|
| "Sensor not detected" | Check if ZKFinger service running: `net start ZKFinger` |
| Port 8098 error | Restart service: `net stop ZKFinger && net start ZKFinger` |
| Fingerprint not recognized | Enroll student first via `/admin.php` → "Enroll Fingerprint" |
| No students showing | Import database: phpmyadmin → import `database/kiosk_system.sql` |
| Apache won't start | Check if port 80 is free, or change port in XAMPP config |

---

## File Reference

| File | Purpose |
|------|---------|
| `ZKTECO_SETUP.md` | **← Full setup guide** (comprehensive) |
| `check_zkteco.bat` | Windows batch diagnostic tool |
| `check_zkteco.ps1` | PowerShell diagnostic tool |
| `assets/js/biometric.js` | ZKTeco integration code (pre-configured) |

---

## Need Help?

1. **Run diagnostics:**
   - Windows: Double-click `check_zkteco.bat`
   - PowerShell: `powershell -ExecutionPolicy Bypass -File check_zkteco.ps1`

2. **Read full guide:**
   - Open `ZKTECO_SETUP.md` in any text editor

3. **Browser console:** F12 → Console tab for JavaScript errors

---

**System Ready! Start testing at:**
### 🔗 http://localhost/kiosk-system/index.php
