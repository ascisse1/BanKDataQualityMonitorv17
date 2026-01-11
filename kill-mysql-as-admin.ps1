# =====================================================
# Kill MySQL Process - Run as Administrator
# =====================================================

# Check if running as Administrator
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "This script requires Administrator privileges." -ForegroundColor Red
    Write-Host ""
    Write-Host "Please run PowerShell as Administrator and try again:" -ForegroundColor Yellow
    Write-Host "  1. Right-click PowerShell" -ForegroundColor Yellow
    Write-Host "  2. Select 'Run as Administrator'" -ForegroundColor Yellow
    Write-Host "  3. Navigate to this directory" -ForegroundColor Yellow
    Write-Host "  4. Run: .\kill-mysql-as-admin.ps1" -ForegroundColor Yellow
    Write-Host ""

    # Try to relaunch as admin
    $answer = Read-Host "Do you want to restart as Administrator? (Y/N)"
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
Write-Host "  Kill MySQL Process (Administrator)" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Find processes using port 3306
$connections = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue

if ($connections) {
    foreach ($conn in $connections) {
        $processId = $conn.OwningProcess
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue

        if ($process) {
            Write-Host "Found process:" -ForegroundColor $Yellow
            Write-Host "  Name: $($process.Name)" -ForegroundColor $Yellow
            Write-Host "  PID:  $processId" -ForegroundColor $Yellow
            Write-Host ""

            Write-Host "Stopping process..." -ForegroundColor $Yellow
            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
                Write-Host "[OK] Process stopped successfully!" -ForegroundColor $Green
                Write-Host ""
            } catch {
                Write-Host "[ERROR] Failed to stop process: $_" -ForegroundColor $Red
                Write-Host ""
                Write-Host "Try stopping MySQL service instead:" -ForegroundColor $Yellow
                Write-Host "  net stop MySQL80" -ForegroundColor $Green
                Write-Host "  OR" -ForegroundColor $Yellow
                Write-Host "  Stop-Service -Name MySQL80 -Force" -ForegroundColor $Green
                Write-Host ""
            }
        }
    }
} else {
    Write-Host "[OK] Port 3306 is available!" -ForegroundColor $Green
    Write-Host ""
}

Write-Host "You can now start Docker services:" -ForegroundColor $Yellow
Write-Host "  .\docker-start.ps1" -ForegroundColor $Green
Write-Host ""

Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
