Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Nettoyage des Ports" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ports = @(3307, 6379, 8080, 9083, 5174, 3001)
$portNames = @{
    3307 = "MySQL Docker"
    6379 = "Redis"
    8080 = "Spring Boot Backend"
    9083 = "Keycloak"
    5174 = "Vite Frontend"
    3001 = "Node.js Backend"
}

foreach ($port in $ports) {
    $portName = $portNames[$port]
    Write-Host "Verification du port $port ($portName)..." -ForegroundColor Yellow

    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue

    if ($connections) {
        foreach ($conn in $connections) {
            $processId = $conn.OwningProcess

            if ($processId -gt 0) {
                try {
                    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
                    if ($process) {
                        $processName = $process.ProcessName
                        Write-Host "  [TROUVE] PID: $processId ($processName)" -ForegroundColor Red

                        # Ne pas tuer les processus Docker
                        if ($processName -notlike "*docker*" -and $processName -notlike "*com.docker*") {
                            Write-Host "  [ACTION] Arret du processus..." -ForegroundColor Yellow
                            Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                            Start-Sleep -Milliseconds 500
                            Write-Host "  [OK] Processus arrete" -ForegroundColor Green
                        } else {
                            Write-Host "  [INFO] Processus Docker, ignoré" -ForegroundColor Gray
                        }
                    }
                } catch {
                    Write-Host "  [ATTENTION] Erreur lors de l'arret: $_" -ForegroundColor Yellow
                }
            }
        }
    } else {
        Write-Host "  [OK] Port libre" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Nettoyage Termine!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Vous pouvez maintenant:" -ForegroundColor Cyan
Write-Host "  1. Demarrer Docker: .\docker-setup.ps1" -ForegroundColor White
Write-Host "  2. Charger les migrations: .\docker-load-migrations.ps1" -ForegroundColor White
Write-Host "  3. Demarrer le backend: cd backend-java && mvn spring-boot:run" -ForegroundColor White
Write-Host "  4. Demarrer le frontend: npm run dev" -ForegroundColor White
Write-Host ""
