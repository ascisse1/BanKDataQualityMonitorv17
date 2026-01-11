# =====================================================
# Kill Process Using MySQL Port 3306
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Kill Process on Port 3306" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

Write-Host "Searching for process using port 3306..." -ForegroundColor $Yellow
Write-Host ""

# Find the process using port 3306
$connections = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue

if ($connections) {
    foreach ($conn in $connections) {
        $processId = $conn.OwningProcess
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue

        if ($process) {
            Write-Host "Found process:" -ForegroundColor $Green
            Write-Host "  Process Name: $($process.Name)" -ForegroundColor $Yellow
            Write-Host "  Process ID:   $processId" -ForegroundColor $Yellow
            Write-Host ""

            Write-Host "Attempting to stop process..." -ForegroundColor $Yellow
            try {
                Stop-Process -Id $processId -Force
                Write-Host "Process stopped successfully!" -ForegroundColor $Green
            } catch {
                Write-Host "Failed to stop process: $_" -ForegroundColor $Red
                Write-Host "Try running as Administrator" -ForegroundColor $Yellow
            }
            Write-Host ""
        } else {
            Write-Host "Process ID $processId found but process details unavailable" -ForegroundColor $Red
        }
    }
} else {
    Write-Host "No process found using port 3306" -ForegroundColor $Green
    Write-Host "Port is available!" -ForegroundColor $Green
}

Write-Host ""
Write-Host "You can now try starting Docker services again:" -ForegroundColor $Yellow
Write-Host "  .\docker-start.ps1" -ForegroundColor $Green
Write-Host ""
