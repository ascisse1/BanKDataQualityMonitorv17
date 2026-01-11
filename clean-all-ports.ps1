Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Nettoyage des Ports" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$ports = @(3307, 6379, 6380, 8080, 9083, 9084, 5174, 3001)
$portNames = @{
    3307 = "MySQL Docker"
    6379 = "Redis"
    6380 = "Redis (Alternative)"
    8080 = "Spring Boot Backend"
    9083 = "Keycloak"
    9084 = "Keycloak (Alternative)"
    5174 = "Vite Frontend"
    3001 = "Node.js Backend"
}

function Test-PortFree {
    param([int]$port)
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    return $null -eq $connections
}

function Stop-PortProcess {
    param([int]$port, [string]$portName)

    Write-Host "Verification du port $port ($portName)..." -ForegroundColor Yellow

    $maxAttempts = 5
    $attempt = 0

    while (-not (Test-PortFree -port $port) -and $attempt -lt $maxAttempts) {
        $attempt++

        $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue

        if ($connections) {
            foreach ($conn in $connections) {
                $processId = $conn.OwningProcess

                if ($processId -gt 0) {
                    try {
                        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
                        if ($process) {
                            $processName = $process.ProcessName

                            # Ne pas tuer les processus Docker
                            if ($processName -notlike "*docker*" -and $processName -notlike "*com.docker*") {
                                Write-Host "  [Tentative $attempt/$maxAttempts] Arret du processus PID $processId ($processName)" -ForegroundColor Gray
                                Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                                Start-Sleep -Seconds 2
                            } else {
                                Write-Host "  [INFO] Processus Docker detecte, ignoré" -ForegroundColor Gray
                                return $false
                            }
                        }
                    } catch {
                        Write-Host "  [ERREUR] Impossible d'arreter le processus: $_" -ForegroundColor Red
                    }
                }
            }
        }

        # Verifier si le port est libre maintenant
        if (Test-PortFree -port $port) {
            Write-Host "  [OK] Port $port libere!" -ForegroundColor Green
            return $true
        }

        if ($attempt -lt $maxAttempts) {
            Write-Host "  [ATTENTE] Port encore occupe, nouvelle tentative..." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }

    if (Test-PortFree -port $port) {
        Write-Host "  [OK] Port $port libre" -ForegroundColor Green
        return $true
    } else {
        Write-Host "  [ATTENTION] Port $port toujours occupe apres $maxAttempts tentatives" -ForegroundColor Red
        Write-Host "  [INFO] Vous devrez peut-etre redemarrer votre ordinateur" -ForegroundColor Yellow
        return $false
    }
}

$allPortsFree = $true

foreach ($port in $ports) {
    $portName = $portNames[$port]
    $result = Stop-PortProcess -port $port -portName $portName

    if (-not $result) {
        $allPortsFree = $false
    }

    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan

if ($allPortsFree) {
    Write-Host "Nettoyage Termine - Tous les ports sont libres!" -ForegroundColor Green
} else {
    Write-Host "Nettoyage Termine avec Avertissements" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Certains ports sont encore occupes." -ForegroundColor Yellow
    Write-Host "Solutions possibles:" -ForegroundColor Cyan
    Write-Host "  1. Arreter Docker Desktop completement" -ForegroundColor White
    Write-Host "  2. Redemarrer Windows" -ForegroundColor White
    Write-Host "  3. Utiliser un autre port dans docker-compose.yml" -ForegroundColor White
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($allPortsFree) {
    Write-Host "Vous pouvez maintenant:" -ForegroundColor Cyan
    Write-Host "  .\start-everything.ps1" -ForegroundColor White
}

Write-Host ""
