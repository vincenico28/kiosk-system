# ZKTeco Support Request
## FPSensor SDK Integration Issue - COM Registration Error (0x80004005)

---

## SYSTEM INFORMATION

**Operating System:**
- OS: Microsoft Windows 11 Pro N
- Architecture: 64-bit
- Build Number: 26200

**Hardware:**
- ZKTeco Fingerprint Reader: Connected via USB
- RAM: [Your system specs]
- Processor: [Your processor info]

**Software Environment:**
- XAMPP (Apache, MySQL, PHP) running on Windows
- PHP Version: [Check via phpinfo()]
- MySQL Version: [Check via MySQL]

---

## FPSENSOR SDK DETAILS

**FPSensor Installation:**
- Installation Path: `C:\Program Files (x86)\FPSensor\`
- SDK Version: 6.0 (biokey.ocx v6.0.0.175)
- Component: biokey.ocx (Active X Control)
- ProgID: `ZKFPEngX.ZKFPEnrollment`

**Available Components:**
```
C:\Program Files (x86)\FPSensor\Biokey\
  ├── biokey.ocx (883,712 bytes) [MAIN COMPONENT]
  ├── iZHost.exe [Service binary]
  ├── genpcid10.exe [GUI utility]
  ├── zkfputil.dll
  ├── ZKFPCap_ASYNC.dll
  ├── USB.dll
  ├── libcorrect.dll
  ├── libsilkid.dll
  ├── mi.dll
  ├── wd_utils.dll
  ├── usb_dll.dll
  └── ZKFPSensors/ [Additional modules]
```

---

## INTEGRATION APPROACH

**Objective:**
Integrate ZKTeco fingerprint reader with web-based kiosk system for student enrollment and identity verification.

**Current Architecture:**
```
Web Browser (JavaScript)
    ↓
PHP Backend (Apache)
    ↓
[ATTEMPTED] COM Bridge using biokey.ocx
    ↓
FPSensor SDK
    ↓
USB Fingerprint Reader
```

**Technologies Used:**
- Frontend: HTML5, JavaScript (biometric.js module)
- Backend: PHP with Apache
- Database: MySQL (storing student fingerprints)
- OS: Windows 11 Pro N (64-bit)

---

## ERROR ENCOUNTERED

**Error Details:**
```
Error Code: 0x80004005 (E_FAIL)
Operation: regsvr32.exe registration of biokey.ocx
Result: DllRegisterServer failed
```

**Detailed Error Message:**
```
The module 'C:\Program Files (x86)\FPSensor\Biokey\biokey.ocx' was loaded 
but the call to DllRegisterServer failed with error code 0x80004005.
```

**Registration Attempts (All Failed):**
1. ✗ `regsvr32 "C:\Program Files (x86)\FPSensor\Biokey\biokey.ocx"`
2. ✗ `C:\Windows\SysWOW64\regsvr32.exe "C:\Program Files (x86)\FPSensor\Biokey\biokey.ocx"` (32-bit version)
3. ✗ Unregister + Re-register with environment PATH setup
4. ✗ VBScript COM bridge (also failed)
5. ✗ After closing all FPSensor processes

---

## TROUBLESHOOTING STEPS COMPLETED

✅ **Verified:**
- biokey.ocx file exists and is readable: `C:\Program Files (x86)\FPSensor\Biokey\biokey.ocx` (883 KB)
- File is valid Windows OCX (ActiveX control)
- FPSensor SDK installed correctly
- Fingerprint reader hardware is connected and recognized by OS
- PHP-COM extension (php_com_dotnet) is enabled in php.ini
- Apache/PHP service can read the file

✅ **Attempted Workarounds:**
- VBScript COM bridge (cscript.exe) - Same COM error
- Alternative registration methods (direct DLL, 32-bit regsvr32) - All failed
- Searched for alternative APIs: No REST API, .NET SDK, or CLI tools found in SDK

❌ **What's Blocking Real Fingerprints:**
- biokey.ocx COM object cannot be instantiated
- System-level COM registration fails at DllRegisterServer
- Likely causes:
  - Missing Windows system dependencies
  - .NET Framework version incompatibility
  - Architecture mismatch (32-bit OCX on 64-bit Windows?)
  - Corrupted or incompatible SDK installation

---

## WHAT WE NEED FROM ZKTECO

**Please provide ONE of the following solutions:**

### Option A: Fix/Update the SDK
- [ ] Compatible FPSensor SDK version for Windows 11 Pro N (64-bit)
- [ ] Detailed installation guide with system prerequisites
- [ ] Required .NET Framework version and dependencies
- [ ] Help debugging DllRegisterServer failure

### Option B: Alternative Integration Method
- [ ] REST API or HTTP Web Service for fingerprint capture
- [ ] Command-line tool (CLI) that can be called from PHP
- [ ] .NET Core/Framework wrapper DLL
- [ ] Python module or binding
- [ ] Documentation for direct USB driver access

### Option C: Pre-registration/Pre-deployment
- [ ] Pre-configured OCX that's already registered
- [ ] Installation package that handles registration automatically
- [ ] Virtual machine image with working FPSensor integration
- [ ] Sample code for Windows 11 64-bit environment

### Option D: Professional Services
- [ ] Custom SDK build for this system
- [ ] Integration support/consulting
- [ ] Alternative fingerprint device recommendation that works with PHP

---

## CURRENT WORKAROUND

**Demo Mode (Fully Functional):**
The system currently works in **demo mode** with simulated fingerprints:
- All enrollment and verification flows work
- Database schema supports real fingerprints
- Can instantly switch to real fingerprints once SDK is fixed
- Student management, queuing, and admin dashboards fully operational

**This Allows:**
- Complete system testing and UAT (User Acceptance Testing)
- Student enrollment and verification workflows
- Queue management and admin functions
- Easy migration to real fingerprints later

---

## NEXT STEPS

1. Send this request to ZKTeco support with your contact information
2. Provide them with:
   - FPSensor SDK installer version (check your installation media)
   - System specifications (CPU, RAM, OS build)
   - Specific use case (web-based PHP integration)

3. Ask for priority support given the clear documentation

**ZKTeco Support Contact:**
- Website: www.zkteco.com
- Email: [Check their website for support@zkteco.com]
- Phone: [Check website for support hotline]

---

## TECHNICAL NOTES FOR SUPPORT TEAM

- **PHP-COM Extension:** Enabled (`extension=php_com_dotnet` in php.ini)
- **XAMPP Configuration:** Standard XAMPP installation with Apache + PHP + MySQL
- **PHP Version:** [Run `php -v` to confirm]
- **PHP Architecture:** 32-bit or 64-bit [Check phpinfo()]
- **Module Path:** `C:\xampp\php\ext\php_com_dotnet.dll`

**Code Attempted:**
```php
$biokey = new COM("ZKFPEngX.ZKFPEnrollment");  // Fails: Invalid syntax
```

**Error Output:**
```
Failed to create COM object `ZKFPEngX.ZKFPEnrollment': Invalid syntax
```

---

## ATTACHMENTS TO INCLUDE

When contacting ZKTeco, provide:
1. This document
2. FPSensor SDK version (screenshot of installation folder properties)
3. Windows System Information (Settings > System > About)
4. PHP Configuration (output of `phpinfo()`)
5. Error logs from system event viewer

---

**Status:** Waiting for ZKTeco support response  
**Date:** March 18, 2026  
**System:** Windows 11 Pro N, 64-bit
