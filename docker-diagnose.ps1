# =====================================================
# BSIC Data Quality Platform - Docker Diagnostic
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"
$White = "White"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Docker Environment Diagnostic" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# 1. Check Docker Desktop installation
Write-Host "1. Checking Docker Desktop installation..." -ForegroundColor $Yellow
$dockerDesktopPath = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
if (Test-Path $dockerDesktopPath) {
    Write-Host "   [OK] Docker Desktop is installed" -ForegroundColor $Green
} else {
    Write-Host "   [ERROR] Docker Desktop not found" -ForegroundColor $Red
    Write-Host "   Please install: https://www.docker.com/products/docker-desktop/" -ForegroundColor $Yellow
}

# 2. Check Docker executable
Write-Host ""
Write-Host "2. Checking Docker executable..." -ForegroundColor $Yellow
$dockerExePath = "C:\Program Files\Docker\Docker\resources\bin\docker.exe"
if (Test-Path $dockerExePath) {
    Write-Host "   [OK] Docker executable found: $dockerExePath" -ForegroundColor $Green

    # Get real Docker version
    $dockerVersion = & $dockerExePath --version
    Write-Host "   Real Docker version: $dockerVersion" -ForegroundColor $Green
} else {
    Write-Host "   [WARNING] Standard Docker path not found" -ForegroundColor $Yellow
}

# 3. Check for intercepted docker command
Write-Host ""
Write-Host "3. Checking for command interception..." -ForegroundColor $Yellow
$dockerCommand = Get-Command docker -ErrorAction SilentlyContinue
if ($dockerCommand) {
    Write-Host "   'docker' command resolves to: $($dockerCommand.Source)" -ForegroundColor $Yellow

    if ($dockerCommand.Source -like "*node_modules*") {
        Write-Host "   [WARNING] Docker command is intercepted by node_modules!" -ForegroundColor $Red
        Write-Host "   This is the cause of your issues." -ForegroundColor $Red
    } elseif ($dockerCommand.Source -like "*docker.ps1*") {
        Write-Host "   [WARNING] Docker command is using a PowerShell script" -ForegroundColor $Yellow
    } else {
        Write-Host "   [OK] Docker command looks normal" -ForegroundColor $Green
    }
}

# Test the docker command
Write-Host ""
Write-Host "4. Testing 'docker' command..." -ForegroundColor $Yellow
$testOutput = docker --version 2>&1
Write-Host "   Output: $testOutput" -ForegroundColor $Yellow

if ($testOutput -like "*1.0.0*" -or $testOutput -like "*Saved file tree*") {
    Write-Host "   [ERROR] Docker command is definitely intercepted!" -ForegroundColor $Red
} elseif ($testOutput -like "*Docker version*") {
    Write-Host "   [OK] Docker command works correctly" -ForegroundColor $Green
}

# 4. Check if Docker is running
Write-Host ""
Write-Host "5. Checking if Docker daemon is running..." -ForegroundColor $Yellow
try {
    $null = & $dockerExePath ps 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   [OK] Docker daemon is running" -ForegroundColor $Green
    } else {
        Write-Host "   [ERROR] Docker daemon is not running" -ForegroundColor $Red
        Write-Host "   Please start Docker Desktop" -ForegroundColor $Yellow
    }
} catch {
    Write-Host "   [ERROR] Cannot connect to Docker daemon" -ForegroundColor $Red
    Write-Host "   Please start Docker Desktop" -ForegroundColor $Yellow
}

# 5. Check for running containers
Write-Host ""
Write-Host "6. Checking for running containers..." -ForegroundColor $Yellow
try {
    $containers = & $dockerExePath compose ps --format json 2>&1 | ConvertFrom-Json
    if ($containers) {
        Write-Host "   Found $($containers.Count) container(s):" -ForegroundColor $Green
        $containers | ForEach-Object {
            Write-Host "   - $($_.Name) ($($_.Service)) - $($_.State)" -ForegroundColor $Green
        }
    } else {
        Write-Host "   No containers are currently running" -ForegroundColor $Yellow
    }
} catch {
    Write-Host "   No containers are currently running" -ForegroundColor $Yellow
}

# 6. Check .env file
Write-Host ""
Write-Host "7. Checking configuration..." -ForegroundColor $Yellow
if (Test-Path .env) {
    Write-Host "   [OK] .env file exists" -ForegroundColor $Green
} else {
    Write-Host "   [WARNING] .env file not found" -ForegroundColor $Yellow
    if (Test-Path .env.example) {
        Write-Host "   Run: Copy-Item .env.example .env" -ForegroundColor $Yellow
    }
}

# 7. Summary and recommendations
Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Summary & Recommendations" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

if ($dockerCommand.Source -like "*node_modules*") {
    Write-Host "ISSUE DETECTED: Docker command is intercepted by node_modules" -ForegroundColor $Red
    Write-Host ""
    Write-Host "Solutions:" -ForegroundColor $Yellow
    Write-Host "  1. Use the provided scripts (RECOMMENDED):" -ForegroundColor $Green
    Write-Host "     .\docker-start.ps1" -ForegroundColor $White
    Write-Host "     .\docker-stop.ps1" -ForegroundColor $White
    Write-Host "     .\docker-logs.ps1" -ForegroundColor $White
    Write-Host ""
    Write-Host "  2. Use Docker with full path:" -ForegroundColor $Green
    Write-Host "     & '$dockerExePath' compose up -d" -ForegroundColor $White
    Write-Host ""
    Write-Host "  3. See DOCKER_FIX_GUIDE.md for more details" -ForegroundColor $Green
} else {
    Write-Host "Your Docker environment looks good!" -ForegroundColor $Green
    Write-Host ""
    Write-Host "To start services:" -ForegroundColor $Yellow
    Write-Host "  .\docker-start.ps1" -ForegroundColor $White
}

Write-Host ""
