# =====================================================
# BSIC Data Quality Platform - Logs Viewer (Windows)
# =====================================================

param(
    [string]$service = ""
)

$Blue = "Blue"
$Yellow = "Yellow"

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
Write-Host "  Docker Logs Viewer" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

if ([string]::IsNullOrEmpty($service)) {
    Write-Host "Available services:" -ForegroundColor $Yellow
    & $DockerExe compose ps --services
    Write-Host ""
    Write-Host "Usage: .\docker-logs.ps1 [service-name]" -ForegroundColor $Yellow
    Write-Host "Example: .\docker-logs.ps1 backend" -ForegroundColor $Yellow
    Write-Host ""
    Write-Host "To view all logs:" -ForegroundColor $Yellow
    & $DockerExe compose logs -f --tail=100
} else {
    Write-Host "Showing logs for: $service" -ForegroundColor $Yellow
    Write-Host ""
    & $DockerExe compose logs -f --tail=100 $service
}
