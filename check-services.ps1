# Script de Vérification de l'État de Tous les Services
# Author: Assistant
# Date: 2026-01-08

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Vérification des Services BSIC BDQM" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allServicesUp = $true

# Function pour vérifier un service Docker
function Test-DockerService {
    param(
        [string]$Name,
        [string]$Port
    )

    $container = docker ps --filter "name=$Name" --format "{{.Names}}|{{.Status}}" 2>$null
    if ($container) {
        $info = $container -split '\|'
        $containerName = $info[0]
        $status = $info[1]

        if ($status -match "Up") {
            Write-Host "✓ $Name" -ForegroundColor Green -NoNewline
            Write-Host " [$containerName] " -ForegroundColor Gray -NoNewline
            Write-Host "Port: $Port" -ForegroundColor DarkGray
            return $true
        } else {
            Write-Host "✗ $Name" -ForegroundColor Red -NoNewline
            Write-Host " [$containerName] " -ForegroundColor Gray -NoNewline
            Write-Host "Status: $status" -ForegroundColor Yellow
            return $false
        }
    } else {
        Write-Host "✗ $Name" -ForegroundColor Red -NoNewline
        Write-Host " - Conteneur non trouvé" -ForegroundColor Yellow
        return $false
    }
}

# Function pour vérifier un service HTTP
function Test-HttpService {
    param(
        [string]$Name,
        [string]$Url,
        [int]$TimeoutSec = 3
    )

    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec $TimeoutSec -ErrorAction Stop
        Write-Host "✓ $Name" -ForegroundColor Green -NoNewline
        Write-Host " - Répond correctement " -ForegroundColor Gray -NoNewline
        Write-Host "[$Url]" -ForegroundColor DarkGray
        return $true
    } catch {
        Write-Host "✗ $Name" -ForegroundColor Red -NoNewline
        Write-Host " - Ne répond pas " -ForegroundColor Yellow -NoNewline
        Write-Host "[$Url]" -ForegroundColor DarkGray
        return $false
    }
}

# Vérifier Docker
Write-Host "--- Docker ---" -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "✓ Docker est en cours d'exécution" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "✗ Docker n'est pas en cours d'exécution" -ForegroundColor Red
    Write-Host "Veuillez démarrer Docker Desktop" -ForegroundColor Yellow
    exit 1
}

# Vérifier les services Docker
Write-Host "--- Services Docker ---" -ForegroundColor Yellow
$mysqlUp = Test-DockerService -Name "mysql" -Port "3306"
$redisUp = Test-DockerService -Name "redis" -Port "6379"
$keycloakUp = Test-DockerService -Name "keycloak" -Port "9083"
Write-Host ""

$allServicesUp = $mysqlUp -and $redisUp -and $keycloakUp

# Vérifier les services HTTP
Write-Host "--- Services Web ---" -ForegroundColor Yellow

# Keycloak Health
if ($keycloakUp) {
    $keycloakHealthy = Test-HttpService -Name "Keycloak Health" -Url "http://localhost:9083/health"
    $allServicesUp = $allServicesUp -and $keycloakHealthy
}

# Backend Spring Boot
$backendUp = Test-HttpService -Name "Backend Spring Boot" -Url "http://localhost:8080/actuator/health"
$allServicesUp = $allServicesUp -and $backendUp

# Frontend
$frontendUp = Test-HttpService -Name "Frontend Vite" -Url "http://localhost:5174"

Write-Host ""

# Résumé
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Résumé" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($allServicesUp) {
    Write-Host "✓ Tous les services requis sont opérationnels!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Vous pouvez accéder à l'application :" -ForegroundColor Cyan
    Write-Host "  Frontend : http://localhost:5174" -ForegroundColor White
    Write-Host "  Backend  : http://localhost:8080" -ForegroundColor White
    Write-Host "  Keycloak : http://localhost:9083/admin" -ForegroundColor White
    Write-Host ""
    Write-Host "Credentials :" -ForegroundColor Cyan
    Write-Host "  Admin Keycloak : admin / admin" -ForegroundColor Gray
    Write-Host "  Application    : admin@bsic.ci / admin123" -ForegroundColor Gray
} else {
    Write-Host "⚠ Certains services ne sont pas démarrés" -ForegroundColor Yellow
    Write-Host ""

    # Recommandations
    Write-Host "--- Actions Recommandées ---" -ForegroundColor Yellow
    Write-Host ""

    if (-not $mysqlUp) {
        Write-Host "▸ MySQL n'est pas démarré. Lancez :" -ForegroundColor Yellow
        Write-Host "  docker compose up -d mysql" -ForegroundColor White
        Write-Host ""
    }

    if (-not $redisUp) {
        Write-Host "▸ Redis n'est pas démarré. Lancez :" -ForegroundColor Yellow
        Write-Host "  docker compose up -d redis" -ForegroundColor White
        Write-Host ""
    }

    if (-not $keycloakUp) {
        Write-Host "▸ Keycloak n'est pas démarré. Lancez :" -ForegroundColor Yellow
        Write-Host "  cd backend-java/src/main/docker" -ForegroundColor White
        Write-Host "  docker compose -f keycloak.yml up -d" -ForegroundColor White
        Write-Host ""
    }

    if (-not $backendUp) {
        Write-Host "▸ Backend Spring Boot n'est pas démarré. Lancez :" -ForegroundColor Yellow
        Write-Host "  cd backend-java" -ForegroundColor White
        Write-Host "  mvn spring-boot:run" -ForegroundColor White
        Write-Host ""
        Write-Host "  OU utilisez le script de démarrage rapide :" -ForegroundColor Yellow
        Write-Host "  .\start-backend.ps1" -ForegroundColor White
        Write-Host ""
    }

    if (-not $frontendUp) {
        Write-Host "▸ Frontend n'est pas démarré. Lancez :" -ForegroundColor Yellow
        Write-Host "  npm run dev" -ForegroundColor White
        Write-Host ""
    }
}

Write-Host ""
Write-Host "Pour plus d'informations, consultez START_COMPLETE_APP.md" -ForegroundColor Cyan
