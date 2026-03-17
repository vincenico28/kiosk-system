# 🎓 Biometric Self-Service Kiosk System
### School Queue Management — Registrar & Cashier

---

## 📦 Project Structure

```
kiosk-system/
├── index.php            ← Biometric login screen (fingerprint + optional face)
├── kiosk.php            ← Service selection interface
├── confirm.php          ← Queue confirmation & receipt
├── admin.php            ← Admin dashboard (real-time)
├── config.php           ← DB configuration (shared)
├── .htaccess            ← Apache settings
│
├── api/
│   ├── get_student.php      ← POST: verify fingerprint_id → return student
│   ├── create_request.php   ← POST: create queue request
│   ├── get_requests.php     ← GET:  fetch all/filtered requests + stats
│   └── update_status.php    ← POST: update request status
│
├── database/
│   └── kiosk.sql            ← Full schema + sample data
│
└── assets/
    ├── css/style.css         ← Full responsive stylesheet
    └── js/
        ├── biometric.js      ← Fingerprint + face simulation module
        ├── kiosk.js          ← Service selection logic
        └── admin.js          ← Dashboard logic + polling
```

---

## 🚀 Setup (XAMPP)

### Step 1 — Copy project
Copy the `kiosk-system/` folder to:
```
C:\xampp\htdocs\kiosk-system\
```

### Step 2 — Start XAMPP
Start **Apache** and **MySQL** in XAMPP Control Panel.

### Step 3 — Import database
1. Open [http://localhost/phpmyadmin](http://localhost/phpmyadmin)
2. Click **Import** tab
3. Choose `database/kiosk.sql`
4. Click **Go**

### Step 4 — Configure (if needed)
Edit `config.php` if your MySQL credentials differ:
```php
define('DB_HOST', 'localhost');
define('DB_USER', 'root');     // ← your MySQL user
define('DB_PASS', '');         // ← your MySQL password
define('DB_NAME', 'kiosk_system');
```

### Step 5 — Open in browser
| Page | URL |
|------|-----|
| Kiosk Login | http://localhost/kiosk-system/ |
| Kiosk Service | http://localhost/kiosk-system/kiosk.php |
| Confirmation | http://localhost/kiosk-system/confirm.php |
| Admin Dashboard | http://localhost/kiosk-system/admin.php |

---

## 🎯 How to Use

### Kiosk Flow
1. Open **index.php** on a tablet/browser
2. **Click the fingerprint icon** (simulates sensor press), OR
3. **Click any student name** in the demo panel to simulate that student
4. (Optional) Face verification runs with browser camera → skip if unavailable
5. Choose a **department tab** (Registrar / Cashier)
6. Tap a **service button** to join the queue
7. Queue number is displayed on the confirmation screen
8. Click **Print Receipt** for a printable version

### Admin Dashboard
1. Open **admin.php** in a separate browser tab
2. Dashboard auto-refreshes every **5 seconds**
3. Use filter buttons and department dropdown to filter requests
4. **▶ Start** → marks a request as *Processing*
5. **✓ Done** → marks a request as *Completed*
6. 🔔 Sound plays when new requests arrive (click bell to toggle)

---

## 🔢 Queue Number Format

| Department | Format | Example |
|------------|--------|---------|
| Registrar | `R-NNN` | `R-001`, `R-002` |
| Cashier   | `C-NNN` | `C-001`, `C-002` |

- Counters reset each day automatically
- Generated atomically in the database to avoid duplicates

---

## 👥 Sample Students (10 included)

| Student ID  | Name                        | Course            | Fingerprint ID  |
|-------------|-----------------------------|--------------------|-----------------|
| 2024-0001   | Juan dela Cruz              | BS Computer Science | FP-A1B2C3D4     |
| 2024-0002   | Maria Santos                | BS Info Technology | FP-E5F6G7H8     |
| 2024-0003   | Carlos Reyes                | BS Accountancy     | FP-I9J0K1L2     |
| 2024-0004   | Ana Liza Mendoza            | BS Bus. Admin      | FP-M3N4O5P6     |
| 2024-0005   | Jose Miguel Buenaventura    | BS Civil Eng.      | FP-Q7R8S9T0     |
| 2024-0006   | Kristine Joy Villanueva     | BS Nursing         | FP-U1V2W3X4     |
| 2024-0007   | Rafael Antonio Lim          | BS Electronics     | FP-Y5Z6A7B8     |
| 2024-0008   | Princess Dianne Torres      | BS Psychology      | FP-C9D0E1F2     |
| 2024-0009   | John Paul Fernandez         | BS Architecture    | FP-G3H4I5J6     |
| 2024-0010   | Sophia Grace Aquino         | BS Education       | FP-K7L8M9N0     |

---

## 🔐 Security Features

- **PDO prepared statements** throughout — no SQL injection
- **Input sanitization** on all API endpoints
- **Method validation** (POST-only where needed)
- **ENUM constraints** for status and department fields
- **Foreign key constraints** for data integrity
- **Directory listing disabled** via .htaccess

---

## 🛠️ API Reference

### `POST api/get_student.php`
```json
Request:  { "fingerprint_id": "FP-A1B2C3D4" }
Response: { "success": true, "student": { ...student fields } }
```

### `POST api/create_request.php`
```json
Request:  { "student_id": "2024-0001", "service_type": "Request Transcript", "department": "Registrar" }
Response: { "success": true, "queue_number": "R-004", "request_id": 8, ... }
```

### `GET api/get_requests.php`
```
?status=Pending&department=Registrar
Response: { "success": true, "requests": [...], "stats": {...}, "count": 3 }
```

### `POST api/update_status.php`
```json
Request:  { "id": 5, "status": "Completed" }
Response: { "success": true, "request": { ...updated fields } }
```

---

## � ZKTeco Fingerprint Reader Integration

This system is **pre-configured for ZKTeco USB fingerprint sensors** (ZK4500, SLK20R, U are F702, etc.). The system automatically detects the reader and switches between **live mode** and **demo mode**.

### How It Works

1. **Automatic Detection** — biometric.js checks if ZKFinger WebAPI is running
   - **Live Mode** — Reader connected → captures real fingerprints
   - **Demo Mode** — Reader not available → simulates with demo students

2. **Fingerprint Matching**
   - Sensor captures image and extracts template
   - Template is hashed to create `fingerprint_id`
   - `fingerprint_id` is matched against enrolled students in database

### Quick Setup

⚡ **5-minute setup:**
1. Install [ZKFinger WebAPI Service](https://www.zkteco.com/)
2. Connect ZKTeco USB reader to computer
3. Run diagnostics: `check_zkteco.ps1` or `check_zkteco.bat`
4. Start XAMPP (Apache + MySQL)
5. Open http://localhost/kiosk-system/

### Full Setup Guide

📖 **For detailed setup instructions:**
- **Quick Start:** Read [`QUICKSTART.md`](QUICKSTART.md)
- **Full Guide:** Read [`ZKTECO_SETUP.md`](ZKTECO_SETUP.md)

### Configuration

The system configuration is in [`assets/js/biometric.js`](assets/js/biometric.js#L7-L8):

```javascript
const ZK_SERVICE_URL = 'http://localhost:8098';  // ZKFinger WebAPI
const ZK_TIMEOUT_MS  = 15000;                    // 15 second timeout
```

**Change these if:**
- ZKFinger running on different port → update `8098`
- ZKFinger on different machine → replace `localhost` with IP address
- Network is slow → increase `ZK_TIMEOUT_MS` to `20000` or higher

### Troubleshooting

| Issue | Solution |
|-------|----------|
| "Sensor not detected" | Service not running. Start ZKFinger or run `check_zkteco.ps1` |
| Port 8098 error | ZKFinger service stopped. Restart via Services or `net start ZKFinger` |
| Fingerprint not recognized | Student not enrolled. Use Admin panel to enroll first |
| No device in Device Manager | USB driver not installed. Install from ZKTeco support portal |

### Diagnostic Tools

```bash
# Windows batch script
check_zkteco.bat

# Windows PowerShell script
powershell -ExecutionPolicy Bypass -File check_zkteco.ps1

# Linux/Mac bash script
bash validate_config.sh
```

---

## 📋 Tech Stack

| Layer    | Technology        |
|----------|-------------------|
| Frontend | HTML5, CSS3, Vanilla JS |
| Backend  | PHP 7.4+ (PDO)    |
| Database | MySQL 5.7+        |
| Server   | Apache (XAMPP)    |
| Fonts    | Syne + DM Sans (Google Fonts) |
