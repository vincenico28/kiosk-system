<?php
// ============================================================
// api/fingerprint_capture.php
// PHP-COM Bridge to ZKTeco FPSensor SDK (biokey.ocx)
// Provides fingerprint capture via ActiveX control
// ============================================================

require_once '../config.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['success' => false, 'error' => 'Method not allowed.'], 405);
}

$action = isset($_POST['action']) ? sanitize($_POST['action']) : '';

// ============================================================
// ACTION: Initialize the fingerprint scanner
// ============================================================
if ($action === 'init') {
    try {
        // Try to create COM object for biokey.ocx
        $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
        
        if (!$biokey) {
            jsonResponse([
                'success' => false,
                'available' => false,
                'error' => 'biokey.ocx not available',
                'message' => 'FPSensor SDK not properly installed or COM not enabled in PHP'
            ]);
        }

        // Initialize the device
        $ret = $biokey->Init();
        
        if ($ret === 0) {
            jsonResponse([
                'success' => true,
                'available' => true,
                'message' => 'Fingerprint scanner initialized successfully',
                'deviceCount' => 1
            ]);
        } else {
            jsonResponse([
                'success' => false,
                'available' => false,
                'error' => "Device initialization failed (error code: $ret)",
                'message' => 'Ensure fingerprint reader is connected to USB'
            ]);
        }
    } catch (Exception $e) {
        jsonResponse([
            'success' => false,
            'available' => false,
            'error' => $e->getMessage(),
            'message' => 'COM extension may be disabled. Please enable php_com_dotnet in php.ini or use demo mode.'
        ]);
    }
}

// ============================================================
// ACTION: Capture fingerprint image
// ============================================================
else if ($action === 'capture') {
    try {
        $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
        $biokey->Init();
        
        // Set timeout (in milliseconds)
        $timeout = isset($_POST['timeout']) ? (int)$_POST['timeout'] : 15000;
        
        // Capture fingerprint
        $ret = $biokey->AcquireFingerprint();
        
        if ($ret === 0) {
            // Get the template data
            $template = $biokey->Template;
            $quality = $biokey->TemplateQuality ?? 0;
            
            jsonResponse([
                'success' => true,
                'template' => $template,
                'quality' => $quality,
                'message' => 'Fingerprint captured successfully'
            ]);
        } else {
            jsonResponse([
                'success' => false,
                'error' => "Capture failed (error code: $ret)",
                'message' => 'Could not capture fingerprint. Please try again.'
            ]);
        }
    } catch (Exception $e) {
        jsonResponse([
            'success' => false,
            'error' => $e->getMessage(),
            'message' => 'Fingerprint capture error'
        ]);
    }
}

// ============================================================
// ACTION: Verify fingerprint against template
// ============================================================
else if ($action === 'verify') {
    try {
        $referenceTemplate = isset($_POST['referenceTemplate']) ? sanitize($_POST['referenceTemplate']) : '';
        
        if (empty($referenceTemplate)) {
            jsonResponse(['success' => false, 'error' => 'Reference template required'], 400);
        }
        
        $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
        $biokey->Init();
        
        // Capture new fingerprint
        $ret = $biokey->AcquireFingerprint();
        
        if ($ret !== 0) {
            jsonResponse([
                'success' => false,
                'error' => 'Failed to capture fingerprint for verification'
            ]);
        }
        
        // Set reference template and verify
        $biokey->Template = $referenceTemplate;
        $matchScore = $biokey->Match();
        
        // Match score interpretation: 0-10 = no match, 10+ = match (threshold typically 50+)
        $isMatch = $matchScore >= 50;
        
        jsonResponse([
            'success' => true,
            'matched' => $isMatch,
            'score' => $matchScore,
            'message' => $isMatch ? 'Fingerprint verified successfully' : 'Fingerprint does not match'
        ]);
    } catch (Exception $e) {
        jsonResponse([
            'success' => false,
            'error' => $e->getMessage()
        ]);
    }
}

// ============================================================
// ACTION: Get device information
// ============================================================
else if ($action === 'getDevices') {
    try {
        $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
        $ret = $biokey->Init();
        
        if ($ret === 0) {
            jsonResponse([
                'success' => true,
                'DeviceCount' => 1,
                'Devices' => [
                    [
                        'DeviceId' => 1,
                        'DeviceName' => 'ZKTeco FPSensor',
                        'DeviceType' => 'USB Fingerprint Reader'
                    ]
                ]
            ]);
        } else {
            jsonResponse([
                'success' => false,
                'DeviceCount' => 0,
                'Devices' => [],
                'error' => 'Device not ready'
            ]);
        }
    } catch (Exception $e) {
        jsonResponse([
            'success' => false,
            'DeviceCount' => 0,
            'Devices' => [],
            'error' => 'COM interface not available'
        ]);
    }
}

// ============================================================
// Invalid action
// ============================================================
else {
    jsonResponse([
        'success' => false,
        'error' => 'Invalid action: ' . $action,
        'validActions' => ['init', 'capture', 'verify', 'getDevices']
    ], 400);
}
?>
