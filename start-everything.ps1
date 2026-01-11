Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Demarrage Complet BSIC Data Quality" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Etape 0: Verifier que Docker est demarre
Write-Host "[0/5] Verification de Docker..." -ForegroundColor Yellow
try {
    docker ps 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ATTENTION] Docker Desktop n'est pas demarre!" -ForegroundColor Red
        Write-Host ""
        Write-Host "Pour demarrer l'application, Docker Desktop doit etre en cours d'execution." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Solutions:" -ForegroundColor Cyan
        Write-Host "  1. Demarrer Docker Desktop manuellement" -ForegroundColor White
        Write-Host "     - Cherchez 'Docker Desktop' dans le menu Demarrer" -ForegroundColor Gray
        Write-Host "     - Attendez que l'icone devienne verte (30-60 secondes)" -ForegroundColor Gray
        Write-Host "     - Relancez ce script" -ForegroundColor Gray
        Write-Host ""
        Write-Host "  2. Utiliser le script automatique" -ForegroundColor White
        Write-Host "     - Executez: .\start-docker-desktop.ps1" -ForegroundColor Gray
        Write-Host "     - Puis relancez: .\start-everything.ps1" -ForegroundColor Gray
        Write-Host ""

        $response = Read-Host "Voulez-vous que je demarre Docker Desktop automatiquement? (O/N)"

        if ($response -eq "O" -or $response -eq "o") {
            Write-Host ""
            Write-Host "Lancement de Docker Desktop..." -ForegroundColor Yellow
            & ".\start-docker-desktop.ps1"

            if ($LASTEXITCODE -ne 0) {
                Write-Host ""
                Write-Host "[ERREUR] Impossible de demarrer Docker Desktop automatiquement" -ForegroundColor Red
                Write-Host "Veuillez le demarrer manuellement et reessayer" -ForegroundColor Yellow
                exit 1
            }
        } else {
            Write-Host ""
            Write-Host "[INFO] Demarrez Docker Desktop et relancez ce script" -ForegroundColor Cyan
            exit 0
        }
    } else {
        Write-Host "[OK] Docker est demarre et pret" -ForegroundColor Green
    }
} catch {
    Write-Host "[ERREUR] Impossible de verifier l'etat de Docker" -ForegroundColor Red
    Write-Host "Verifiez que Docker Desktop est installe" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Etape 1: Nettoyer tous les ports
Write-Host "[1/5] Nettoyage des ports..." -ForegroundColor Yellow

function Test-PortFree {
    param([int]$port)
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    return $null -eq $connections
}

$ports = @(3307, 6379, 8080, 9083, 5174, 3001)
$portNames = @{
    3307 = "MySQL"
    6379 = "Redis"
    8080 = "Backend"
    9083 = "Keycloak"
    5174 = "Frontend"
    3001 = "Node API"
}

$criticalPorts = @(6379, 9083)
$allCriticalPortsFree = $true

foreach ($port in $ports) {
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connections) {
        foreach ($conn in $connections) {
            $processId = $conn.OwningProcess
            if ($processId -gt 0) {
                try {
                    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
                    if ($process -and $process.ProcessName -notlike "*docker*") {
                        Write-Host "  Arret processus sur port $port ($($portNames[$port]))" -ForegroundColor Gray
                        Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                        Start-Sleep -Seconds 2
                    }
                } catch {}
            }
        }
    }

    # Verifier si les ports critiques sont vraiment libres
    if ($criticalPorts -contains $port) {
        if (-not (Test-PortFree -port $port)) {
            $allCriticalPortsFree = $false
            Write-Host "  [ATTENTION] Port $port ($($portNames[$port])) toujours occupe!" -ForegroundColor Red
        }
    }
}

if (-not $allCriticalPortsFree) {
    Write-Host ""

    $redisBlocked = -not (Test-PortFree -port 6379)
    $keycloakBlocked = -not (Test-PortFree -port 9083)

    if ($redisBlocked -and $keycloakBlocked) {
        Write-Host "[ATTENTION] Ports Redis (6379) et Keycloak (9083) sont occupes!" -ForegroundColor Red
    } elseif ($redisBlocked) {
        Write-Host "[ATTENTION] Le port Redis 6379 est toujours occupe!" -ForegroundColor Red
    } elseif ($keycloakBlocked) {
        Write-Host "[ATTENTION] Le port Keycloak 9083 est toujours occupe!" -ForegroundColor Red
    }

    Write-Host ""
    Write-Host "Solutions possibles:" -ForegroundColor Yellow

    if ($redisBlocked) {
        Write-Host "  - Redis: Executer .\fix-redis-port.ps1 (change vers port 6380)" -ForegroundColor White
    }
    if ($keycloakBlocked) {
        Write-Host "  - Keycloak: Executer .\fix-keycloak-port.ps1 (change vers port 9084)" -ForegroundColor White
    }

    Write-Host "  - Arreter Docker Desktop completement puis relancer" -ForegroundColor White
    Write-Host "  - Redemarrer Windows" -ForegroundColor White
    Write-Host ""

    $response = Read-Host "Voulez-vous changer les ports automatiquement? (O/N)"

    if ($response -eq "O" -or $response -eq "o") {
        Write-Host ""

        if ($redisBlocked) {
            Write-Host "Configuration de Redis sur le port 6380..." -ForegroundColor Yellow
            & ".\fix-redis-port.ps1"
            Write-Host ""
        }

        if ($keycloakBlocked) {
            Write-Host "Configuration de Keycloak sur le port 9084..." -ForegroundColor Yellow
            & ".\fix-keycloak-port.ps1"
            Write-Host ""
        }

        Write-Host "[OK] Ports reconfigures, continuation du demarrage..." -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "[ERREUR] Impossible de continuer avec des ports occupes" -ForegroundColor Red
        if ($redisBlocked) {
            Write-Host "Executez: .\fix-redis-port.ps1" -ForegroundColor Yellow
        }
        if ($keycloakBlocked) {
            Write-Host "Executez: .\fix-keycloak-port.ps1" -ForegroundColor Yellow
        }
        exit 1
    }
}

Write-Host "[OK] Ports nettoyes" -ForegroundColor Green

# Etape 2: Demarrer Docker
Write-Host ""
Write-Host "[2/5] Demarrage des services Docker..." -ForegroundColor Yellow
& ".\docker-setup.ps1"

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "[ERREUR] Echec du demarrage Docker" -ForegroundColor Red
    exit 1
}

# Etape 3: Charger les migrations
Write-Host ""
Write-Host "[3/6] Chargement des migrations..." -ForegroundColor Yellow
& ".\docker-load-migrations.ps1"

# Etape 3.5: Attendre que Keycloak soit pret
Write-Host ""
Write-Host "[4/6] Attente du demarrage de Keycloak..." -ForegroundColor Yellow

# Detecter le port Keycloak
$keycloakPort = "9084"
if (Test-Path ".env") {
    $envContent = Get-Content ".env" -Raw
    if ($envContent -match 'KEYCLOAK_PORT=(\d+)') {
        $keycloakPort = $matches[1]
    } elseif ($envContent -match 'KEYCLOAK_AUTH_SERVER_URL=http://localhost:(\d+)') {
        $keycloakPort = $matches[1]
    }
}

$keycloakUrl = "http://localhost:$keycloakPort/realms/bsic-bank/.well-known/openid-configuration"
Write-Host "  Verification: $keycloakUrl" -ForegroundColor Gray

$keycloakReady = $false
$maxKeycloakWait = 120
$waitedKeycloak = 0

while (-not $keycloakReady -and $waitedKeycloak -lt $maxKeycloakWait) {
    Start-Sleep -Seconds 5
    $waitedKeycloak += 5

    try {
        $response = Invoke-WebRequest -Uri $keycloakUrl -TimeoutSec 3 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            $keycloakReady = $true
            Write-Host "  [OK] Keycloak est pret!" -ForegroundColor Green
        }
    } catch {
        Write-Host "  [$waitedKeycloak/$maxKeycloakWait sec] Keycloak demarre..." -ForegroundColor Gray
    }
}

if (-not $keycloakReady) {
    Write-Host "  [ATTENTION] Keycloak prend plus de temps que prevu" -ForegroundColor Yellow
    Write-Host "  Le backend pourrait echouer au demarrage" -ForegroundColor Yellow
    Write-Host "  Attendez que Keycloak soit pret puis redemarrez le backend" -ForegroundColor Yellow
} else {
    Write-Host "  [OK] Keycloak operationnel sur le port $keycloakPort" -ForegroundColor Green
}

# Etape 4: Demarrer le backend Java
Write-Host ""
Write-Host "[5/6] Demarrage du backend Spring Boot..." -ForegroundColor Yellow
Write-Host "  URL: http://localhost:8080" -ForegroundColor Gray
Write-Host ""
Write-Host "  [INFO] Le backend va demarrer dans un nouveau terminal" -ForegroundColor Cyan
Write-Host "  [INFO] Attendez 30-45 secondes pour le demarrage complet" -ForegroundColor Cyan
Write-Host ""

$backendPath = Join-Path $PSScriptRoot "backend-java"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$backendPath'; mvn spring-boot:run"

Write-Host "  [OK] Backend en cours de demarrage..." -ForegroundColor Green
Write-Host "  Attente de 45 secondes..." -ForegroundColor Gray

# Attendre que le backend soit pret
$backendReady = $false
$maxWait = 60
$waited = 0

while (-not $backendReady -and $waited -lt $maxWait) {
    Start-Sleep -Seconds 5
    $waited += 5

    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            $backendReady = $true
            Write-Host "  [OK] Backend demarre!" -ForegroundColor Green
        }
    } catch {
        Write-Host "  [$waited/$maxWait sec] Attente du backend..." -ForegroundColor Gray
    }
}

if (-not $backendReady) {
    Write-Host "  [ATTENTION] Le backend prend plus de temps que prevu" -ForegroundColor Yellow
    Write-Host "  Verifiez le terminal du backend pour les erreurs" -ForegroundColor Yellow
}

# Etape 6: Demarrer le frontend
Write-Host ""
Write-Host "[6/6] Demarrage du frontend..." -ForegroundColor Yellow
Write-Host "  URL: http://localhost:5174" -ForegroundColor Gray
Write-Host ""
Write-Host "  [INFO] Le frontend va demarrer dans un nouveau terminal" -ForegroundColor Cyan
Write-Host ""

Start-Process powershell -ArgumentList "-NoExit", "-Command", "npm run dev"

Write-Host "  [OK] Frontend en cours de demarrage..." -ForegroundColor Green

# Attendre un peu pour le frontend
Start-Sleep -Seconds 5

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Demarrage Termine!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Services disponibles:" -ForegroundColor Cyan
Write-Host "  - Frontend:   http://localhost:5174" -ForegroundColor White
Write-Host "  - Backend:    http://localhost:8080" -ForegroundColor White
Write-Host "  - MySQL:      localhost:3307 (bdqm/bdqm)" -ForegroundColor White

# Detecter le port Keycloak actuel
$keycloakPort = "9083"
if (Test-Path ".env") {
    $envContent = Get-Content ".env" -Raw
    if ($envContent -match 'KEYCLOAK_PORT=(\d+)') {
        $keycloakPort = $matches[1]
    } elseif ($envContent -match 'http://localhost:(\d+)') {
        $keycloakPort = $matches[1]
    }
}
Write-Host "  - Keycloak:   http://localhost:$keycloakPort (admin/admin)" -ForegroundColor White

# Detecter le port Redis actuel
$redisPort = "6379"
if (Test-Path ".env") {
    $envContent = Get-Content ".env" -Raw
    if ($envContent -match 'REDIS_PORT=(\d+)') {
        $redisPort = $matches[1]
    }
}
Write-Host "  - Redis:      localhost:$redisPort" -ForegroundColor White

Write-Host "  - Grafana:    http://localhost:3000 (admin/admin)" -ForegroundColor White
Write-Host ""
Write-Host "Utilisateurs de test:" -ForegroundColor Cyan
Write-Host "  - admin@bsic.ci / admin123 (Admin)" -ForegroundColor White
Write-Host "  - auditor@bsic.ci / auditor123 (Auditor)" -ForegroundColor White
Write-Host "  - agency@bsic.ci / agency123 (Agency)" -ForegroundColor White
Write-Host ""
Write-Host "Si vous rencontrez des problemes:" -ForegroundColor Yellow
Write-Host "  1. Verifiez les terminaux du backend et frontend" -ForegroundColor Gray
Write-Host "  2. Verifiez les logs Docker: docker-compose -f docker-compose.full.yml logs" -ForegroundColor Gray
Write-Host "  3. Executez: .\clean-all-ports.ps1 pour nettoyer les ports" -ForegroundColor Gray
Write-Host ""
Write-Host "Pret a l'emploi!" -ForegroundColor Green
Write-Host ""
