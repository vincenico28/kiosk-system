<?php
// ============================================================
// api/fingerprint_capture.php (IMPROVED)
// ZKTeco FPSensor Integration with VBScript + COM Fallback
// ============================================================

require_once '../config.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['success' => false, 'error' => 'Method not allowed.'], 405);
}

$action = isset($_POST['action']) ? sanitize($_POST['action']) : '';

// ============================================================
// Try VBScript bridge first (more reliable on Windows)
// ============================================================
function tryVBScriptBridge($action, $args = []) {
    $vbsPath = __DIR__ . '/fingerprint_vbs.vbs';
    
    if (!file_exists($vbsPath)) {
        return null; // VBS file not available
    }
    
    // Build command
    $cmd = 'cscript.exe "' . $vbsPath . '" ' . escapeshellarg($action);
    foreach ($args as $arg) {
        $cmd .= ' ' . escapeshellarg($arg);
    }
    
    // Execute with output capture
    $output = null;
    $return = 0;
    exec($cmd . ' 2>&1', $output, $return);
    
    if ($return === 0 && !empty($output)) {
        $result = @json_decode(implode('', $output), true);
        if ($result !== null) {
            return $result;
        }
    }
    
    return null; // VBS failed, try COM
}

// ============================================================
// Fallback: Try COM interface directly
// ============================================================
function tryCOMBridge($action, $args = []) {
    try {
        if ($action === 'init') {
            $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
            if (!$biokey) {
                return ['success' => false, 'error' => 'COM object creation failed'];
            }
            $ret = $biokey->Init();
            return [
                'success' => ($ret === 0),
                'error' => ($ret === 0) ? null : "Init failed with code $ret"
            ];
            
        } elseif ($action === 'capture') {
            $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
            $biokey->Init();
            $ret = $biokey->AcquireFingerprint();
            
            if ($ret === 0) {
                $template = $biokey->Template;
                return [
                    'success' => true,
                    'template' => bin2hex($template)
                ];
            }
            return ['success' => false, 'error' => "Capture failed with code $ret"];
            
        } elseif ($action === 'verify') {
            $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
            $refTemplate = hex2bin($args[0] ?? '');
            $newTemplate = hex2bin($args[1] ?? '');
            
            $score = 0;
            $ret = $biokey->Match($refTemplate, $newTemplate, $score);
            
            return [
                'success' => ($ret === 0),
                'score' => $score,
                'error' => ($ret === 0) ? null : "Match failed with code $ret"
            ];
        }
    } catch (Exception $e) {
        return ['success' => false, 'error' => $e->getMessage()];
    }
    
    return ['success' => false, 'error' => 'Unknown action'];
}

// ============================================================
// ACTION: Initialize the fingerprint scanner
// ============================================================
if ($action === 'init') {
    // Try VBScript first
    $result = tryVBScriptBridge('init');
    
    // Fallback to COM
    if ($result === null) {
        $result = tryCOMBridge('init');
    }
    
    if ($result && $result['success']) {
        jsonResponse([
            'success' => true,
            'available' => true,
            'message' => 'Fingerprint scanner ready',
            'deviceCount' => 1
        ]);
    } else {
        jsonResponse([
            'success' => false,
            'available' => false,
            'error' => $result['error'] ?? 'Unknown error',
            'message' => 'FPSensor not available - using demo mode'
        ]);
    }
}

// ============================================================
// ACTION: Get devices status
// ============================================================
else if ($action === 'getDevices') {
    $result = tryVBScriptBridge('init');
    if ($result === null) {
        $result = tryCOMBridge('init');
    }
    
    if ($result && $result['success']) {
        jsonResponse([
            'success' => true,
            'Devices' => [['DeviceID' => 0, 'DeviceName' => 'Primary']],
            'DeviceCount' => 1
        ]);
    } else {
        jsonResponse([
            'success' => false,
            'DeviceCount' => 0,
            'message' => 'No fingerprint devices detected'
        ]);
    }
}

// ============================================================
// ACTION: Capture fingerprint
// ============================================================
else if ($action === 'capture') {
    // Try VBScript first
    $result = tryVBScriptBridge('capture', [$_POST['timeout'] ?? '15000']);
    
    // Fallback to COM
    if ($result === null) {
        $result = tryCOMBridge('capture');
    }
    
    if ($result) {
        jsonResponse($result);
    } else {
        jsonResponse([
            'success' => false,
            'error' => 'Fingerprint capture failed',
            'message' => 'Check FPSensor connection and try again'
        ]);
    }
}

// ============================================================
// ACTION: Verify fingerprint (for pre-enrolled fingerprints in DB)
// ============================================================
else if ($action === 'verify') {
    $refTemplate = $_POST['ref_template'] ?? '';
    $newTemplate = $_POST['new_template'] ?? '';
    
    if (!$refTemplate || !$newTemplate) {
        jsonResponse(['success' => false, 'error' => 'Missing template data']);
    }
    
    // Try VBScript first
    $result = tryVBScriptBridge('verify', [$refTemplate, $newTemplate]);
    
    // Fallback to COM
    if ($result === null) {
        $result = tryCOMBridge('verify', [$refTemplate, $newTemplate]);
    }
    
    if ($result) {
        jsonResponse($result);
    } else {
        jsonResponse([
            'success' => false,
            'error' => 'Fingerprint verification failed'
        ]);
    }
}

// ============================================================
// Unknown action
// ============================================================
else {
    jsonResponse(['success' => false, 'error' => "Unknown action: $action"], 400);
}

function jsonResponse($data, $statusCode = 200) {
    http_response_code($statusCode);
    echo json_encode($data);
    exit;
}

function sanitize($input) {
    return htmlspecialchars(strip_tags($input));
}
?>
