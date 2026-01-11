# =====================================================
# BSIC Data Quality Platform - Stop Script (Windows)
# =====================================================

param(
    [switch]$volumes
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
Write-Host "  Stopping Docker Services" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Check for --volumes flag
if ($volumes) {
    Write-Host "WARNING: This will remove all data volumes!" -ForegroundColor $Red
    $response = Read-Host "Are you sure? (yes/no)"
    if ($response -ne "yes") {
        Write-Host "Operation cancelled" -ForegroundColor $Yellow
        exit 0
    }
}

# Stop services
Write-Host "Stopping services..." -ForegroundColor $Yellow
& $DockerExe compose down

if ($volumes) {
    Write-Host "Removing volumes..." -ForegroundColor $Yellow
    & $DockerExe compose down -v
    Write-Host "All data has been removed" -ForegroundColor $Red
}

Write-Host ""
Write-Host "Services stopped successfully" -ForegroundColor $Green
Write-Host ""
Write-Host "To start services again:" -ForegroundColor $Blue
Write-Host "  .\docker-start.ps1 [dev|prod]" -ForegroundColor $Yellow
Write-Host ""
