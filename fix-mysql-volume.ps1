# =====================================================
# Fix MySQL Volume - Clean Start
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Fix MySQL Volume" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

Write-Host "WARNING: This will delete all MySQL data!" -ForegroundColor $Red
Write-Host ""
$response = Read-Host "Are you sure you want to continue? (yes/no)"

if ($response -ne "yes") {
    Write-Host "Operation cancelled." -ForegroundColor $Yellow
    exit
}

Write-Host ""
Write-Host "Step 1: Stopping MySQL container..." -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose stop mysql
Write-Host "[OK] MySQL stopped" -ForegroundColor $Green
Write-Host ""

Write-Host "Step 2: Removing MySQL container..." -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose rm -f mysql
Write-Host "[OK] Container removed" -ForegroundColor $Green
Write-Host ""

Write-Host "Step 3: Finding MySQL volume..." -ForegroundColor $Yellow
$volumes = & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume ls --format "{{.Name}}" | Select-String "mysql"

if ($volumes) {
    Write-Host "Found volumes:" -ForegroundColor $Yellow
    $volumes | ForEach-Object { Write-Host "  $_" -ForegroundColor $Cyan }
    Write-Host ""

    Write-Host "Step 4: Removing MySQL volume..." -ForegroundColor $Yellow
    $volumes | ForEach-Object {
        & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume rm $_ 2>$null
    }
    Write-Host "[OK] Volume removed" -ForegroundColor $Green
} else {
    Write-Host "[INFO] No MySQL volume found" -ForegroundColor $Yellow
}

Write-Host ""
Write-Host "Step 5: Recreating MySQL container..." -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d mysql
Write-Host ""

Write-Host "Step 6: Waiting for MySQL to be healthy (this may take 30-60 seconds)..." -ForegroundColor $Yellow
$maxAttempts = 60
$attempt = 0
$healthy = $false

while ($attempt -lt $maxAttempts -and -not $healthy) {
    Start-Sleep -Seconds 2
    $status = & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" inspect bsic-mysql --format='{{.State.Health.Status}}' 2>$null

    if ($status -eq "healthy") {
        $healthy = $true
        Write-Host ""
        Write-Host "[OK] MySQL is healthy!" -ForegroundColor $Green
    } else {
        Write-Host "." -NoNewline -ForegroundColor $Yellow
        $attempt++
    }
}

Write-Host ""
Write-Host ""

if (-not $healthy) {
    Write-Host "[WARNING] MySQL is taking longer than expected to start" -ForegroundColor $Red
    Write-Host ""
    Write-Host "Check logs with:" -ForegroundColor $Yellow
    Write-Host "  .\diagnose-mysql.ps1" -ForegroundColor $Cyan
    Write-Host ""
    Write-Host "Or view live logs:" -ForegroundColor $Yellow
    Write-Host "  & 'C:\Program Files\Docker\Docker\resources\bin\docker.exe' compose logs -f mysql" -ForegroundColor $Cyan
} else {
    Write-Host "==========================================" -ForegroundColor $Blue
    Write-Host "  MySQL Fixed Successfully!" -ForegroundColor $Green
    Write-Host "==========================================" -ForegroundColor $Blue
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor $Yellow
    Write-Host "  1. Start all services:" -ForegroundColor $Yellow
    Write-Host "     .\docker-start.ps1" -ForegroundColor $Cyan
    Write-Host ""
    Write-Host "  2. Initialize database schema:" -ForegroundColor $Yellow
    Write-Host "     npm run db:init" -ForegroundColor $Cyan
    Write-Host ""
}

Write-Host ""
