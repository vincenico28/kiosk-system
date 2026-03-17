<?php
// ============================================================
// test_com.php - Diagnostic test for PHP-COM and FPSensor
// ============================================================

header('Content-Type: text/html; charset=utf-8');
?>
<!DOCTYPE html>
<html>
<head>
    <title>COM & FPSensor Diagnostic</title>
    <style>
        body { font-family: Arial, sans-serif; padding: 2rem; background: #f5f5f5; }
        .container { max-width: 700px; margin: 0 auto; background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; border-bottom: 2px solid #007bff; padding-bottom: 1rem; }
        .check { margin: 1rem 0; padding: 1rem; border-left: 4px solid #ddd; border-radius: 4px; }
        .check.pass { border-left-color: #28a745; background: #f0fdf4; }
        .check.fail { border-left-color: #dc3545; background: #fef2f2; }
        .check.warn { border-left-color: #ffc107; background: #fffbf0; }
        .status { font-weight: bold; padding-right: 0.5rem; }
        .pass .status { color: #28a745; }
        .fail .status { color: #dc3545; }
        .warn .status { color: #ff9800; }
        .details { margin-top: 0.5rem; font-size: 0.9rem; color: #666; }
        code { background: #f4f4f4; padding: 0.2rem 0.4rem; border-radius: 3px; font-family: monospace; }
        .action { margin-top: 2rem; padding: 1rem; background: #e7f3ff; border-left: 4px solid #007bff; border-radius: 4px; }
        .action h3 { margin-top: 0; }
        .action ol { margin: 0.5rem 0; padding-left: 1.5rem; }
        .action li { margin: 0.3rem 0; }
    </style>
</head>
<body>
<div class="container">
    <h1>🔍 COM & FPSensor Diagnostic Report</h1>

    <?php
    
    // Check 1: PHP COM Extension
    echo '<div class="check ' . (extension_loaded('com_dotnet') ? 'pass' : 'fail') . '">';
    echo '<span class="status">' . (extension_loaded('com_dotnet') ? '✓' : '✗') . '</span>';
    echo '<strong>PHP COM Extension</strong>';
    if (extension_loaded('com_dotnet')) {
        echo '<div class="details">COM extension is enabled and available</div>';
    } else {
        echo '<div class="details">COM extension is NOT enabled. Follow setup instructions to enable it in php.ini</div>';
    }
    echo '</div>';

    // Check 2: biokey.ocx Registration
    echo '<div class="check ' . (extension_loaded('com_dotnet') ? 'warn' : 'fail') . '">';
    if (extension_loaded('com_dotnet')) {
        try {
            $biokey = new COM("ZKFPEngX.ZKFPEnrollment");
            echo '<span class="status">✓</span>';
            echo '<strong>FPSensor biokey.ocx</strong>';
            echo '<div class="details">biokey.ocx is registered and accessible</div>';
            
            // Try to initialize
            $ret = $biokey->Init();
            if ($ret === 0 || $ret == "") {
                echo '<div class="details" style="color: #28a745; margin-top: 0.5rem;">✓ Device initialized successfully</div>';
            } else {
                echo '<div class="details" style="color: #ff9800; margin-top: 0.5rem;">⚠ Init returned code: ' . $ret . ' (check if reader is connected)</div>';
            }
        } catch (Exception $e) {
            echo '<span class="status">✗</span>';
            echo '<strong>FPSensor biokey.ocx</strong>';
            echo '<div class="details">Error: ' . htmlspecialchars($e->getMessage()) . '</div>';
            echo '<div class="details">This usually means biokey.ocx is not installed or not registered.</div>';
        }
    } else {
        echo '<span class="status">-</span>';
        echo '<strong>FPSensor biokey.ocx</strong>';
        echo '<div class="details">Cannot test - COM extension not enabled</div>';
    }
    echo '</div>';

    // Check 3: FPSensor SDK Folder
    $fpsensor_path = 'C:\\Program Files (x86)\\FPSensor';
    $has_fpsensor = is_dir($fpsensor_path);
    echo '<div class="check ' . ($has_fpsensor ? 'pass' : 'fail') . '">';
    echo '<span class="status">' . ($has_fpsensor ? '✓' : '✗') . '</span>';
    echo '<strong>FPSensor SDK Installation</strong>';
    if ($has_fpsensor) {
        echo '<div class="details">Found at: ' . $fpsensor_path . '</div>';
        if (is_file($fpsensor_path . '\\bin\\iZHost.exe')) {
            echo '<div class="details">✓ iZHost.exe found</div>';
        }
        if (is_file($fpsensor_path . '\\Biokey\\genpcid10.exe')) {
            echo '<div class="details">✓ genpcid10.exe found</div>';
        }
    } else {
        echo '<div class="details">FPSensor SDK not found at default location</div>';
        echo '<div class="details">Check: ' . $fpsensor_path . '</div>';
    }
    echo '</div>';

    // Check 4: PHP Version
    $php_version = phpversion();
    echo '<div class="check pass">';
    echo '<span class="status">✓</span>';
    echo '<strong>PHP Version</strong>';
    echo '<div class="details">PHP ' . htmlspecialchars($php_version) . '</div>';
    if (version_compare($php_version, '7.0', '<')) {
        echo '<div class="details" style="color: #ff9800;">⚠ PHP 7.0+ recommended for stable COM support</div>';
    }
    echo '</div>';

    // Check 5: API Endpoint
    echo '<div class="check pass">';
    echo '<span class="status">✓</span>';
    echo '<strong>API Endpoint</strong>';
    $api_file = __DIR__ . '/api/fingerprint_capture.php';
    if (file_exists($api_file)) {
        echo '<div class="details">fingerprint_capture.php exists</div>';
    } else {
        echo '<div class="details" style="color: #ff9800;">⚠ fingerprint_capture.php not found</div>';
    }
    echo '</div>';

    ?>

    <div class="action">
        <h3>Next Steps</h3>
        <?php if (extension_loaded('com_dotnet') && $has_fpsensor): ?>
            <p><strong style="color: #28a745;">✓ Your system is ready!</strong></p>
            <ol>
                <li>Connect your ZKTeco fingerprint reader to USB</li>
                <li>Open: <code>http://localhost/kiosk-system/</code></li>
                <li>Click the fingerprint icon</li>
                <li>Place your finger on the reader</li>
            </ol>
        <?php else: ?>
            <p><strong>Required Setup:</strong></p>
            <ol>
                <li><strong>Enable COM in PHP:</strong>
                    <ul>
                        <li>Edit: <code>C:\xampp\php\php.ini</code></li>
                        <li>Find: <code>;extension=php_com_dotnet</code> (around line 900)</li>
                        <li>Remove the semicolon: <code>extension=php_com_dotnet</code></li>
                        <li>Save file</li>
                    </ul>
                </li>
                <li><strong>Restart Apache:</strong>
                    <ul>
                        <li>XAMPP Control Panel → Stop Apache</li>
                        <li>Wait 2 seconds</li>
                        <li>Click Start for Apache</li>
                    </ul>
                </li>
                <li><strong>Re-run this test:</strong> Refresh this page</li>
                <li><strong>Connect reader:</strong> Plug ZKTeco reader to USB</li>
            </ol>
        <?php endif; ?>
    </div>

    <div style="margin-top: 2rem; padding: 1rem; background: #f9f9f9; border-radius: 4px; font-size: 0.9rem; color: #666;">
        <strong>Diagnostic Info:</strong><br>
        OS: <?php echo php_uname(); ?><br>
        SAPI: <?php echo php_sapi_name(); ?><br>
        Loaded Extensions: <?php echo extension_loaded('com_dotnet') ? 'com_dotnet ✓' : 'com_dotnet ✗'; ?>
    </div>
</div>
</body>
</html>
