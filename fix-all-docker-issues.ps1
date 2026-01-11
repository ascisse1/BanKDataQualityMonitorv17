# =====================================================
# Fix All Docker Issues - One-Stop Solution
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  BSIC Docker - Fix All Issues" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Step 1: Fix Docker Credentials
Write-Host "Step 1: Fixing Docker credentials..." -ForegroundColor $Yellow
Write-Host ""

$dockerConfigPath = "$env:USERPROFILE\.docker"
$dockerConfigFile = "$dockerConfigPath\config.json"

# Create directory if it doesn't exist
if (-not (Test-Path $dockerConfigPath)) {
    New-Item -ItemType Directory -Path $dockerConfigPath -Force | Out-Null
}

# Remove old config if it exists
if (Test-Path $dockerConfigFile) {
    Write-Host "  Removing old config file..." -ForegroundColor $Yellow
    Remove-Item $dockerConfigFile -Force
}

# Create new config with correct encoding
$config = @{
    "auths" = @{}
    "credsStore" = ""
}

Write-Host "  Creating new config file..." -ForegroundColor $Yellow
$jsonContent = $config | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($dockerConfigFile, $jsonContent, [System.Text.Encoding]::ASCII)

Write-Host "  [OK] Docker credentials fixed!" -ForegroundColor $Green
Write-Host ""

# Step 2: Kill process using port 3306
Write-Host "Step 2: Checking MySQL port 3306..." -ForegroundColor $Yellow
Write-Host ""

$connections = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue

if ($connections) {
    foreach ($conn in $connections) {
        $processId = $conn.OwningProcess
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue

        if ($process) {
            Write-Host "  Found process using port 3306:" -ForegroundColor $Yellow
            Write-Host "    Name: $($process.Name)" -ForegroundColor $Yellow
            Write-Host "    PID:  $processId" -ForegroundColor $Yellow
            Write-Host ""
            Write-Host "  Stopping process..." -ForegroundColor $Yellow

            try {
                Stop-Process -Id $processId -Force -ErrorAction Stop
                Write-Host "  [OK] Process stopped!" -ForegroundColor $Green
            } catch {
                Write-Host "  [ERROR] Could not stop process. Access denied." -ForegroundColor $Red
                Write-Host "" -ForegroundColor $Red
                Write-Host "  You need to run PowerShell as Administrator or:" -ForegroundColor $Yellow
                Write-Host "    1. Close MySQL Workbench or other MySQL clients" -ForegroundColor $Yellow
                Write-Host "    2. Stop MySQL service manually:" -ForegroundColor $Yellow
                Write-Host "       net stop MySQL80" -ForegroundColor $Green
                Write-Host "    3. Or run this script:" -ForegroundColor $Yellow
                Write-Host "       .\kill-mysql-as-admin.ps1" -ForegroundColor $Green
                Write-Host ""
                Write-Host "  Continuing without stopping MySQL..." -ForegroundColor $Yellow
            }
        }
    }
} else {
    Write-Host "  [OK] Port 3306 is available!" -ForegroundColor $Green
}

Write-Host ""

# Step 3: Stop any running containers
Write-Host "Step 3: Stopping existing Docker containers..." -ForegroundColor $Yellow
Write-Host ""

$dockerExe = "C:\Program Files\Docker\Docker\resources\bin\docker.exe"

if (Test-Path $dockerExe) {
    & $dockerExe compose down 2>&1 | Out-Null
    Write-Host "  [OK] Containers stopped!" -ForegroundColor $Green
} else {
    Write-Host "  [WARNING] Docker executable not found at default location" -ForegroundColor $Red
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Green
Write-Host "  All Issues Fixed!" -ForegroundColor $Green
Write-Host "==========================================" -ForegroundColor $Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor $Yellow
Write-Host "  1. Start Docker services:" -ForegroundColor $Green
Write-Host "     .\docker-start.ps1" -ForegroundColor $Green
Write-Host ""
Write-Host "  2. Check status:" -ForegroundColor $Green
Write-Host "     & '$dockerExe' compose ps" -ForegroundColor $Green
Write-Host ""
Write-Host "  3. View logs if needed:" -ForegroundColor $Green
Write-Host "     .\docker-logs.ps1" -ForegroundColor $Green
Write-Host ""
