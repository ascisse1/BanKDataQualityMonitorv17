# =====================================================
# BSIC Data Quality Platform - Start Script (Windows)
# =====================================================

param(
    [string]$env = "dev"
)

# Colors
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
Write-Host "  Starting Docker Services" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Check if Docker is installed
if (-not (Test-Path "C:\Program Files\Docker\Docker\Docker Desktop.exe")) {
    Write-Host "Error: Docker Desktop is not installed" -ForegroundColor $Red
    Write-Host "Please install Docker Desktop: https://www.docker.com/products/docker-desktop/" -ForegroundColor $Yellow
    exit 1
}

# Check if Docker is running
try {
    & $DockerExe ps | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Docker not running"
    }
} catch {
    Write-Host "Error: Docker is not running" -ForegroundColor $Red
    Write-Host "Please start Docker Desktop and try again" -ForegroundColor $Yellow
    exit 1
}

# Check if .env file exists
if (-not (Test-Path .env)) {
    Write-Host "No .env file found. Creating from .env.example..." -ForegroundColor $Yellow
    if (Test-Path .env.example) {
        Copy-Item .env.example .env
        Write-Host ".env file created successfully" -ForegroundColor $Green
        Write-Host "Please review and update .env file with your configuration" -ForegroundColor $Yellow
    } else {
        Write-Host "Error: .env.example not found" -ForegroundColor $Red
        exit 1
    }
}

# Validate environment
if (($env -ne "dev") -and ($env -ne "prod")) {
    Write-Host "Error: Invalid environment. Use 'dev' or 'prod'" -ForegroundColor $Red
    Write-Host "Usage: .\docker-start.ps1 [dev|prod]" -ForegroundColor $Yellow
    exit 1
}

Write-Host "Starting in $env mode..." -ForegroundColor $Blue

# Build and start services
if ($env -eq "dev") {
    Write-Host "Starting development environment..." -ForegroundColor $Yellow
    & $DockerExe compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
} else {
    Write-Host "Starting production environment..." -ForegroundColor $Yellow
    & $DockerExe compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
}

# Wait for services
Write-Host ""
Write-Host "Waiting for services to be ready..." -ForegroundColor $Yellow
Start-Sleep -Seconds 10

# Check service status
Write-Host ""
Write-Host "Service Status:" -ForegroundColor $Green
& $DockerExe compose ps

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Green
Write-Host "  Services Started Successfully!" -ForegroundColor $Green
Write-Host "==========================================" -ForegroundColor $Green
Write-Host ""
Write-Host "Access URLs:" -ForegroundColor $Blue
Write-Host "  Frontend:    " -NoNewline; Write-Host "http://localhost" -ForegroundColor $Green
Write-Host "  Backend API: " -NoNewline; Write-Host "http://localhost:8080" -ForegroundColor $Green
Write-Host "  Keycloak:    " -NoNewline; Write-Host "http://localhost:8180" -ForegroundColor $Green
Write-Host "  Grafana:     " -NoNewline; Write-Host "http://localhost:3000" -ForegroundColor $Green
Write-Host "  Prometheus:  " -NoNewline; Write-Host "http://localhost:9090" -ForegroundColor $Green
Write-Host ""
Write-Host "Default Credentials:" -ForegroundColor $Blue
Write-Host "  Admin:       " -NoNewline; Write-Host "admin / admin123" -ForegroundColor $Yellow
Write-Host "  Auditor:     " -NoNewline; Write-Host "auditor / auditor123" -ForegroundColor $Yellow
Write-Host "  Agency User: " -NoNewline; Write-Host "agency001 / agency123" -ForegroundColor $Yellow
Write-Host "  Grafana:     " -NoNewline; Write-Host "admin / admin" -ForegroundColor $Yellow
Write-Host "  Keycloak:    " -NoNewline; Write-Host "admin / admin" -ForegroundColor $Yellow
Write-Host ""
Write-Host "Useful Commands:" -ForegroundColor $Blue
Write-Host "  View logs:        " -NoNewline; Write-Host "& '$DockerExe' compose logs -f [service-name]" -ForegroundColor $Yellow
Write-Host "  Stop services:    " -NoNewline; Write-Host ".\docker-stop.ps1" -ForegroundColor $Yellow
Write-Host "  Rebuild services: " -NoNewline; Write-Host ".\docker-rebuild.ps1" -ForegroundColor $Yellow
Write-Host "  Backup data:      " -NoNewline; Write-Host ".\docker-backup.ps1" -ForegroundColor $Yellow
Write-Host ""

# Check MySQL health
$mysqlStatus = (& "$DockerExe" compose ps mysql --format "{{.Status}}" 2>$null)
if ($mysqlStatus -and ($mysqlStatus -like "*Restarting*" -or $mysqlStatus -like "*unhealthy*")) {
    Write-Host "==========================================" -ForegroundColor $Red
    Write-Host "  WARNING: MySQL is not healthy!" -ForegroundColor $Red
    Write-Host "==========================================" -ForegroundColor $Red
    Write-Host ""
    Write-Host "MySQL is restarting continuously. Common causes:" -ForegroundColor $Yellow
    Write-Host "  - Corrupted data volume" -ForegroundColor $Yellow
    Write-Host "  - Insufficient permissions" -ForegroundColor $Yellow
    Write-Host ""
    Write-Host "Quick Fix:" -ForegroundColor $Green
    Write-Host "  .\diagnose-mysql.ps1      # See detailed logs" -ForegroundColor $Cyan
    Write-Host "  .\fix-mysql-volume.ps1    # Remove and recreate" -ForegroundColor $Cyan
    Write-Host ""
    Write-Host "See MYSQL_TROUBLESHOOTING.md for more solutions" -ForegroundColor $Yellow
    Write-Host ""
}
