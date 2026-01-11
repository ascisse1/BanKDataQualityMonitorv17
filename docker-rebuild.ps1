# =====================================================
# BSIC Data Quality Platform - Rebuild Script (Windows)
# =====================================================

param(
    [string]$env = "dev"
)

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

# Docker executable path (avoid node_modules interference)
$DockerExe = "C:\Program Files\Docker\Docker\resources\bin\docker.exe"
if (-not (Test-Path $DockerExe)) {
    $DockerExe = (Get-Command docker.exe -ErrorAction SilentlyContinue).Source
    if (-not $DockerExe) {
        $DockerExe = "docker"
    }
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  BSIC Data Quality Platform" -ForegroundColor $Blue
Write-Host "  Rebuilding Docker Services" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Validate environment
if (($env -ne "dev") -and ($env -ne "prod")) {
    Write-Host "Error: Invalid environment. Use 'dev' or 'prod'" -ForegroundColor $Red
    Write-Host "Usage: .\docker-rebuild.ps1 [dev|prod]" -ForegroundColor $Yellow
    exit 1
}

Write-Host "Rebuilding in $env mode..." -ForegroundColor $Blue

# Stop services
Write-Host "Stopping services..." -ForegroundColor $Yellow
& $DockerExe compose down

# Remove old containers
Write-Host "Removing old containers..." -ForegroundColor $Yellow
& $DockerExe compose rm -f

# Rebuild with no cache
Write-Host "Rebuilding images (this may take several minutes)..." -ForegroundColor $Yellow
if ($env -eq "dev") {
    & $DockerExe compose -f docker-compose.yml -f docker-compose.dev.yml build --no-cache
} else {
    & $DockerExe compose -f docker-compose.yml -f docker-compose.prod.yml build --no-cache
}

# Start services
Write-Host "Starting services..." -ForegroundColor $Yellow
if ($env -eq "dev") {
    & $DockerExe compose -f docker-compose.yml -f docker-compose.dev.yml up -d
} else {
    & $DockerExe compose -f docker-compose.yml -f docker-compose.prod.yml up -d
}

# Wait for services
Write-Host "Waiting for services to be ready..." -ForegroundColor $Yellow
Start-Sleep -Seconds 10

# Check status
Write-Host ""
Write-Host "Service Status:" -ForegroundColor $Green
& $DockerExe compose ps

Write-Host ""
Write-Host "Rebuild completed successfully!" -ForegroundColor $Green
Write-Host ""
