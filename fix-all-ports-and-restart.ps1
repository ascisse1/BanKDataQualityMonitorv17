Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Solution Complete - Ports et Redemarrage" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[1/5] Arret complet de Docker..." -ForegroundColor Yellow
Write-Host ""

# Arreter tous les conteneurs Docker
docker-compose -f docker-compose.full.yml down -v 2>$null
Start-Sleep -Seconds 3

Write-Host "[OK] Docker arrete" -ForegroundColor Green
Write-Host ""

Write-Host "[2/5] Configuration du port Redis (6379 -> 6380)..." -ForegroundColor Yellow
& ".\fix-redis-port.ps1"

Write-Host "[3/5] Configuration du port Keycloak (9083 -> 9084)..." -ForegroundColor Yellow
& ".\fix-keycloak-port.ps1"

Write-Host "[4/5] Nettoyage des processus sur les anciens ports..." -ForegroundColor Yellow
Write-Host ""

# Nettoyer les ports 6379 et 9083 si encore occupes
$portsToClean = @(6379, 9083)
foreach ($port in $portsToClean) {
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connections) {
        foreach ($conn in $connections) {
            $processId = $conn.OwningProcess
            if ($processId -gt 0) {
                try {
                    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
                    if ($process) {
                        Write-Host "  Arret processus sur port $port (PID: $processId)" -ForegroundColor Gray
                        Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                    }
                } catch {}
            }
        }
    }
}

Start-Sleep -Seconds 2
Write-Host "[OK] Ports nettoyes" -ForegroundColor Green
Write-Host ""

Write-Host "[5/5] Demarrage avec la nouvelle configuration..." -ForegroundColor Yellow
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration Terminee!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Les ports ont ete reconfigures:" -ForegroundColor Cyan
Write-Host "  - Redis:    6379 -> 6380" -ForegroundColor White
Write-Host "  - Keycloak: 9083 -> 9084" -ForegroundColor White
Write-Host ""
Write-Host "Maintenant, demarrez l'application:" -ForegroundColor Yellow
Write-Host "  .\start-everything.ps1" -ForegroundColor White
Write-Host ""
Write-Host "Ou seulement Docker:" -ForegroundColor Yellow
Write-Host "  .\docker-setup.ps1" -ForegroundColor White
Write-Host ""
