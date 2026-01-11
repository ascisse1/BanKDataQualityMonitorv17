# =====================================================
# MySQL Diagnostic Script
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  MySQL Container Diagnostic" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Check container status
Write-Host "Container Status:" -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps mysql
Write-Host ""

# Check container logs
Write-Host "Last 50 lines of MySQL logs:" -ForegroundColor $Yellow
Write-Host "==========================================" -ForegroundColor $Blue
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs --tail=50 mysql
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Check if MySQL data volume exists
Write-Host "MySQL Data Volume:" -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume ls | Select-String "mysql"
Write-Host ""

# Check MySQL health
Write-Host "Health Check Details:" -ForegroundColor $Yellow
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" inspect bsic-mysql --format='{{json .State.Health}}' 2>$null
Write-Host ""

Write-Host "Common Issues:" -ForegroundColor $Yellow
Write-Host "  1. Data corruption from previous MySQL instance" -ForegroundColor $Cyan
Write-Host "  2. Insufficient memory or disk space" -ForegroundColor $Cyan
Write-Host "  3. Port conflict (though 3306 seems free now)" -ForegroundColor $Cyan
Write-Host "  4. Incompatible data directory" -ForegroundColor $Cyan
Write-Host ""

Write-Host "Suggested Actions:" -ForegroundColor $Green
Write-Host "  1. Remove MySQL volume and restart:" -ForegroundColor $Yellow
Write-Host "     .\fix-mysql-volume.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  2. View live logs:" -ForegroundColor $Yellow
Write-Host "     & 'C:\Program Files\Docker\Docker\resources\bin\docker.exe' compose logs -f mysql" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  3. Restart MySQL only:" -ForegroundColor $Yellow
Write-Host "     & 'C:\Program Files\Docker\Docker\resources\bin\docker.exe' compose restart mysql" -ForegroundColor $Cyan
Write-Host ""
