# =====================================================
# Stop MySQL Service - Run as Administrator
# =====================================================

# Check if running as Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "This script requires Administrator privileges." -ForegroundColor Red
    Write-Host ""

    $answer = Read-Host "Restart as Administrator? (Y/N)"
    if ($answer -eq "Y" -or $answer -eq "y") {
        Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    }
    exit
}

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Stop MySQL Service" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Common MySQL service names
$serviceNames = @("MySQL", "MySQL80", "MySQL57", "MySQL56", "wampmysqld", "wampmysqld64")

$foundService = $false

foreach ($serviceName in $serviceNames) {
    $service = Get-Service -Name $serviceName -ErrorAction SilentlyContinue

    if ($service) {
        $foundService = $true
        Write-Host "Found MySQL service: $serviceName" -ForegroundColor $Yellow
        Write-Host "  Status: $($service.Status)" -ForegroundColor $Yellow
        Write-Host ""

        if ($service.Status -eq "Running") {
            Write-Host "Stopping service..." -ForegroundColor $Yellow
            try {
                Stop-Service -Name $serviceName -Force -ErrorAction Stop
                Write-Host "[OK] Service stopped!" -ForegroundColor $Green
            } catch {
                Write-Host "[ERROR] Failed to stop service: $_" -ForegroundColor $Red
            }
        } else {
            Write-Host "[INFO] Service is not running" -ForegroundColor $Green
        }
        Write-Host ""
    }
}

if (-not $foundService) {
    Write-Host "No MySQL service found." -ForegroundColor $Yellow
    Write-Host ""
    Write-Host "Looking for processes on port 3306..." -ForegroundColor $Yellow

    $connections = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue

    if ($connections) {
        foreach ($conn in $connections) {
            $processId = $conn.OwningProcess
            $process = Get-Process -Id $processId -ErrorAction SilentlyContinue

            if ($process) {
                Write-Host "Found process: $($process.Name) (PID: $processId)" -ForegroundColor $Yellow
                Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                Write-Host "[OK] Process stopped!" -ForegroundColor $Green
            }
        }
    } else {
        Write-Host "[OK] Port 3306 is available!" -ForegroundColor $Green
    }
}

Write-Host ""
Write-Host "You can now start Docker services:" -ForegroundColor $Yellow
Write-Host "  .\docker-start.ps1" -ForegroundColor $Green
Write-Host ""

Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
