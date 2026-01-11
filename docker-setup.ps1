# Script de configuration Docker pour BSIC Bank Data Quality Monitor

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration Docker" -ForegroundColor Cyan
Write-Host "BSIC Bank Data Quality Monitor" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verifier si Docker est installe
Write-Host "[1/5] Verification de Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Docker trouve: $dockerVersion" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Docker n'est pas installe" -ForegroundColor Red
        Write-Host "Installez Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "[ERREUR] Docker n'est pas installe" -ForegroundColor Red
    Write-Host "Installez Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

# Verifier si Docker est demarre
Write-Host ""
Write-Host "[2/5] Verification du service Docker..." -ForegroundColor Yellow
try {
    docker ps 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Docker est demarre" -ForegroundColor Green
    } else {
        Write-Host "[ERREUR] Docker n'est pas demarre" -ForegroundColor Red
        Write-Host "Demarrez Docker Desktop et reessayez" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "[ERREUR] Docker n'est pas demarre" -ForegroundColor Red
    Write-Host "Demarrez Docker Desktop et reessayez" -ForegroundColor Yellow
    exit 1
}

# Arreter les conteneurs existants
Write-Host ""
Write-Host "[3/6] Nettoyage des conteneurs existants..." -ForegroundColor Yellow
docker-compose -f docker-compose.full.yml down 2>&1 | Out-Null
Write-Host "[OK] Conteneurs arretes" -ForegroundColor Green

# Nettoyer les ports occupes
Write-Host ""
Write-Host "[4/6] Nettoyage des ports occupes..." -ForegroundColor Yellow
$portsToClean = @(6379, 9083)
foreach ($port in $portsToClean) {
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connections) {
        foreach ($conn in $connections) {
            $processId = $conn.OwningProcess
            if ($processId -gt 0) {
                try {
                    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
                    if ($process -and $process.ProcessName -notlike "*docker*") {
                        Write-Host "  Arret du processus sur le port $port (PID: $processId)" -ForegroundColor Gray
                        Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                        Start-Sleep -Milliseconds 500
                    }
                } catch {}
            }
        }
    }
}
Write-Host "[OK] Ports nettoyes" -ForegroundColor Green

# Detecter les ports configures
$redisPort = "6379"
$keycloakPort = "9083"

if (Test-Path "docker-compose.full.yml") {
    $composeContent = Get-Content "docker-compose.full.yml" -Raw
    if ($composeContent -match '"(\d+):6379"') {
        $redisPort = $matches[1]
    }
    if ($composeContent -match '"(\d+):9084"') {
        $keycloakPort = $matches[1]
    } elseif ($composeContent -match '"(\d+):9083"') {
        $keycloakPort = $matches[1]
    }
}

# Demarrer tous les services
Write-Host ""
Write-Host "[5/6] Demarrage des services Docker..." -ForegroundColor Yellow
Write-Host "  - MySQL (port 3307)" -ForegroundColor Gray
Write-Host "  - Keycloak (port $keycloakPort)" -ForegroundColor Gray
Write-Host "  - Redis (port $redisPort)" -ForegroundColor Gray
Write-Host "  - Prometheus (port 9090)" -ForegroundColor Gray
Write-Host "  - Grafana (port 3000)" -ForegroundColor Gray

docker-compose -f docker-compose.full.yml up -d

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Services demarres" -ForegroundColor Green
} else {
    Write-Host "[ERREUR] Erreur lors du demarrage" -ForegroundColor Red
    Write-Host "Executez: docker-compose -f docker-compose.full.yml logs" -ForegroundColor Yellow
    exit 1
}

# Attendre que MySQL soit pret
Write-Host ""
Write-Host "[6/6] Attente du demarrage de MySQL..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
$mysqlReady = $false

while (($attempt -lt $maxAttempts) -and (-not $mysqlReady)) {
    $attempt++
    Write-Host "  Tentative $attempt/$maxAttempts..." -ForegroundColor Gray

    $result = docker exec bsic-mysql mysqladmin ping -h localhost -u bdqm -pbdqm 2>&1
    if ($LASTEXITCODE -eq 0) {
        $mysqlReady = $true
        Write-Host "[OK] MySQL est pret" -ForegroundColor Green
    } else {
        Start-Sleep -Seconds 2
    }
}

if (-not $mysqlReady) {
    Write-Host "[ATTENTION] MySQL met du temps a demarrer" -ForegroundColor Yellow
    Write-Host "Verifiez les logs: docker-compose -f docker-compose.full.yml logs mysql" -ForegroundColor Yellow
}

# Verifier l'etat des services
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Etat des Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

docker-compose -f docker-compose.full.yml ps

# Tester la connexion MySQL
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test de Connexion MySQL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$dbCount = docker exec bsic-mysql mysql -u bdqm -pbdqm -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='bdqm';" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Connexion MySQL reussie" -ForegroundColor Green
    Write-Host "  Tables dans bdqm: $dbCount" -ForegroundColor Gray

    # Tester si les tables existent
    $tableCount = 0
    try {
        $tableCount = [int]$dbCount
    } catch {
        $tableCount = 0
    }

    if ($tableCount -gt 0) {
        Write-Host "[OK] Base de donnees initialisee" -ForegroundColor Green
    } else {
        Write-Host "[ATTENTION] Base de donnees vide - chargez les migrations" -ForegroundColor Yellow
        Write-Host "Executez: .\docker-load-migrations.ps1" -ForegroundColor Cyan
    }
} else {
    Write-Host "[ATTENTION] Impossible de se connecter a MySQL" -ForegroundColor Yellow
    Write-Host "Attendez quelques secondes et reessayez" -ForegroundColor Gray
}

# Resume
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration Terminee!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Services disponibles:" -ForegroundColor Cyan
Write-Host "  - MySQL:      localhost:3307 (bdqm/bdqm)" -ForegroundColor White
Write-Host "  - Keycloak:   http://localhost:9084 (admin/admin)" -ForegroundColor White
Write-Host "  - Redis:      localhost:6380" -ForegroundColor White
Write-Host "  - Prometheus: http://localhost:9090" -ForegroundColor White
Write-Host "  - Grafana:    http://localhost:3000 (admin/admin)" -ForegroundColor White
Write-Host ""
Write-Host "Prochaines etapes:" -ForegroundColor Yellow
Write-Host "  1. Chargez les migrations: .\docker-load-migrations.ps1" -ForegroundColor Gray
Write-Host "  2. Demarrez le backend: cd backend-java" -ForegroundColor Gray
Write-Host "     puis: mvn spring-boot:run" -ForegroundColor Gray
Write-Host "  3. Demarrez le frontend: npm run dev" -ForegroundColor Gray
Write-Host "  4. Accedez a: http://localhost:5174" -ForegroundColor Gray
Write-Host ""
Write-Host "Commandes utiles:" -ForegroundColor Cyan
Write-Host "  docker-compose -f docker-compose.full.yml logs -f       # Voir les logs" -ForegroundColor Gray
Write-Host "  docker-compose -f docker-compose.full.yml ps            # Statut" -ForegroundColor Gray
Write-Host "  docker-compose -f docker-compose.full.yml down          # Arreter" -ForegroundColor Gray
Write-Host "  docker exec -it bsic-mysql mysql -u bdqm -pbdqm bdqm    # Console MySQL" -ForegroundColor Gray
Write-Host ""
