# =====================================================
# Find Process Using Port
# =====================================================

param(
    [Parameter(Mandatory=$false)]
    [int]$Port = 3306
)

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Find Process Using Port $Port" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

Write-Host "Searching for process using port $Port..." -ForegroundColor $Yellow
Write-Host ""

# Find the process using the port
$connections = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue

if ($connections) {
    foreach ($conn in $connections) {
        $processId = $conn.OwningProcess
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue

        if ($process) {
            Write-Host "Found process:" -ForegroundColor $Green
            Write-Host "  Process Name: $($process.Name)" -ForegroundColor $Yellow
            Write-Host "  Process ID:   $processId" -ForegroundColor $Yellow
            Write-Host "  Process Path: $($process.Path)" -ForegroundColor $Yellow
            Write-Host ""

            Write-Host "To stop this process, run one of:" -ForegroundColor $Yellow
            Write-Host "  Stop-Process -Id $processId -Force" -ForegroundColor $Green
            Write-Host "  taskkill /PID $processId /F" -ForegroundColor $Green
            Write-Host ""
        } else {
            Write-Host "Process ID $processId found but process details unavailable" -ForegroundColor $Red
        }
    }
} else {
    Write-Host "No process found using port $Port" -ForegroundColor $Green
    Write-Host "Port is available!" -ForegroundColor $Green
}

Write-Host ""
