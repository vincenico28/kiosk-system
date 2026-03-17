# ZKTeco Fingerprint Reader Integration Setup

## System Overview
Your kiosk system is pre-configured to integrate with ZKTeco USB fingerprint sensors (ZK4500, SLK20R, etc.). This guide walks you through the complete setup process.

---

## Prerequisites

- **ZKTeco USB Fingerprint Reader** (ZK4500, SLK20R, U are F702, etc.)
- **Windows OS** (7/8/10/11)
- **XAMPP** running (Apache + MySQL)
- **ZKFinger WebAPI Service** (required to be running)

---

## Step 1: Install ZKFinger WebAPI Service

### Option A: Download from ZKTeco Official
1. Visit [ZKTeco Support Portal](https://www.zkteco.com/)
2. Search for **"ZKFinger WebAPI"** or **"ZKFinger Service"**
3. Download for Windows
4. Run the installer and follow instructions
5. The service will install at: `C:\Program Files\ZKTeco\ZKFinger\`

### Option B: Using Provided Files
If you have the ZKFinger setup files:
1. Extract `ZKFingerService_Setup.exe` or `.msi` file
2. Double-click and follow the installation wizard
3. Choose default installation folder
4. **Important:** Select ✓ "Start service at Windows startup"

### Option C: Manual Registration (If installed but not running)
```powershell
# Run as Administrator
sc query | findstr ZKFinger
# Should return running status
```

---

## Step 2: Verify ZKFinger Service is Running

### Check Service Status

**Windows 10/11:**
1. Press `Win + R` → type **services.msc** → Enter
2. Scroll down to find **"ZKFinger"** or **"ZKFinger WebAPI"**
3. Status should show **"Running"**
4. Click on it and set **Startup type** to **"Automatic"**

**PowerShell (Administrator):**
```powershell
Get-Service -Name "ZKFinger*" | Select-Object Name, Status, StartType
```

Expected output:
```
Name    Status StartType
----    ------ ---------
ZKFingerWebAPI Running Automatic
```

### Start the Service if Stopped
```powershell
Start-Service -Name "ZKFingerWebAPI"   # or "ZKFinger" depending on installation
```

---

## Step 3: Connect ZKTeco Hardware

1. **Plug USB cable** from fingerprint reader to your computer
2. **Wait 5-10 seconds** for Windows to detect the device
3. **Check Device Manager:**
   - Press `Win + R` → type **devmgmt.msc** → Enter
   - Expand **"Universal Serial Bus controllers"**
   - You should see **"ZKTeco Biometric Device"** or similar

If not detected:
- Try a different USB port (preferably USB 2.0)
- Reinstall ZKTeco drivers from their support portal
- Restart computer

---

## Step 4: Verify Service is Accessible

Open your browser and test the API endpoint:

**Test 1 - Get Devices:**
```
http://localhost:8098/ZKService/GetDevices
```

Expected JSON response:
```json
{
  "DeviceCount": 1,
  "Devices": [
    {
      "DeviceId": 1,
      "DeviceName": "ZK4500",
      "DeviceType": "USB Fingerprint Reader"
    }
  ]
}
```

**Test 2 - Check fingerprint sensor:**
```
http://localhost:8098/ZKService/GetFingerImage
```

Place your finger on the reader. You should get:
```json
{
  "ImageBase64": "iVBORw0KGgo...",
  "Quality": 85
}
```

---

## Step 5: Configure the Kiosk System

### Update biometric.js Configuration

Your `assets/js/biometric.js` is already pre-configured for ZKTeco. Verify these settings:

**Location:** [assets/js/biometric.js](assets/js/biometric.js#L7-L8)

```javascript
const ZK_SERVICE_URL = 'http://localhost:8098';
const ZK_TIMEOUT_MS  = 15000;
```

**To change:** Edit these constants if:
- Service running on different port → update `8098`
- Service on different machine → update localhost to IP address
- Need different timeout → adjust `ZK_TIMEOUT_MS`

### Database Setup

1. **Start MySQL** in XAMPP Control Panel
2. **Open phpMyAdmin:**
   ```
   http://localhost/phpmyadmin
   ```
3. **Import Database:**
   - Click **Import** tab
   - Choose `database/kiosk_system.sql`
   - Click **Import**

The database includes 10 sample students pre-enrolled with fingerprints.

---

## Step 6: Enroll Students

### Via Admin Panel

1. Start Apache in XAMPP
2. Open browser: `http://localhost/kiosk-system/admin.php`
3. Click **"Enroll Fingerprint"** button
4. Enter student details:
   - Student ID
   - Full Name
   - Course
   - Year Level
5. Click **"Scan Fingerprint"**
6. **Place finger firmly on sensor** for 2-3 seconds
7. Click **"Save Student"** when fingerprint is captured
8. ✓ Student is now enrolled

### Batch Enrollment

To enroll multiple students at once, edit `database/kiosk_system.sql` before importing:

```sql
INSERT INTO students (student_id, name, course, year_level, fingerprint_id) VALUES
('2024-0011', 'New Student Name', 'BS Engineering', 4, 'FP-X1Y2Z3A4'),
('2024-0012', 'Another Student', 'BS IT', 2, 'FP-B5C6D7E8');
```

Then import the SQL file.

---

## Step 7: Test the Kiosk System

### Test Login

1. Open: `http://localhost/kiosk-system/index.php`
2. **Live Mode (Sensor Connected):**
   - Place enrolled finger on sensor
   - System should recognize and load student profile
   - Proceed to service selection

3. **Demo Mode (No Sensor):**
   - If sensor not detected, system switches to demo mode
   - Click fingerprint icon to simulate scan
   - Random demo student loads

### Test Service Selection

1. After successful login (or demo), you'll see service options
2. Select a service (e.g., "Request Transcript")
3. Choose department (Registrar or Cashier)
4. Test creates a queue request

### Admin Dashboard

1. Open: `http://localhost/kiosk-system/admin.php`
2. View real-time queue status
3. Manually update request statuses (Pending → Processing → Completed)

---

## Troubleshooting

### Issue: "Sensor not detected" in demo mode

**Check:**
1. Browser console (F12) → Look for errors
2. ZKFinger service running? (Check services.msc)
3. Correct port? (Test http://localhost:8098 in browser)

**Fix:**
```powershell
# Restart the service
Stop-Service -Name "ZKFingerWebAPI"
Start-Service -Name "ZKFingerWebAPI"
```

### Issue: Fingerprint not recognized

**Check:**
1. Finger enrolled correctly?
2. Clean sensor with dry cloth
3. Try different fingers (some have better match)
4. Check database for enrolled fingerprint_id

**Fix:**
```sql
-- View enrolled fingerprints
SELECT student_id, name, fingerprint_id FROM students;

-- Re-enroll student
UPDATE students SET fingerprint_id = 'NEW-FP-ID' WHERE student_id = '2024-0001';
```

### Issue: "Cannot connect to 127.0.0.1:8098"

**Check:**
1. Is ZKFinger service running?
2. Is firewall blocking port 8098?
3. Try ping: `http://localhost:8098/ZKService/GetDevices`

**Fix:**
```powershell
# Check listening ports
netstat -ano | findstr :8098

# Temporarily disable Windows Firewall for testing
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled $false
```

### Issue: Service keeps stopping

**Fix:**
1. Open Services (services.msc)
2. Right-click ZKFingerWebAPI → Properties
3. Set **Recovery** → "Restart the service" after failures
4. Click OK

---

## Configuration Reference

### API Endpoints Used

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/ZKService/GetDevices` | GET | Check if reader is connected |
| `/ZKService/GetFingerImage` | GET | Scan and capture finger image |
| `/ZKService/GetTemplate` | POST | Convert image to template |

### biometric.js Functions

| Function | Purpose |
|----------|---------|
| `initFingerprintScanner()` | Initialize scanner UI and check service |
| `simulateScan()` | Start live scan or demo scan |
| `enrollScan()` | Capture fingerprint for enrollment |
| `_verifyWithBackend()` | Match fingerprint against database |

### Database Schema

**students table:**
- `fingerprint_id` — Unique ZKTeco template hash (FP-XXXXX or ZK-XXXXX)
- `face_id` — Optional facial recognition ID
- All enrollment data stored here

---

## Performance Tips

1. **USB 2.0 Port** — Better than USB 3.0 for older sensors
2. **Consistent Lighting** — Better fingerprint quality
3. **Clean Sensor** — Use microfiber cloth weekly
4. **Timeout Values** — Increase `ZK_TIMEOUT_MS` from 15000 to 20000 if network is slow

---

## Security Notes

⚠️ **Production Considerations:**

1. **Secure Database** — Set password for MySQL root user
2. **HTTPS** — Deploy with SSL certificate in production
3. **API Security** — Add authentication to API endpoints
4. **Fingerprint Storage** — Keep template hashes secure (already done)
5. **Firewall** — Restrict port 8098 to local network only

---

## Still Need Help?

1. **Check System Logs:**
   ```powershell
   Get-EventLog -LogName System -Source ZK* -Newest 10
   ```

2. **Browser Console:**
   - Press **F12** → Console tab
   - Check for JavaScript errors

3. **PHP Errors:**
   - Check `C:\xampp\apache\logs\error_log`

---

**Version:** 1.0
**Last Updated:** March 2026
**System:** Biometric Self-Service Kiosk v1.0
