# Script de Démarrage Rapide du Backend Spring Boot
# Author: Assistant
# Date: 2026-01-08

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Démarrage du Backend Spring Boot" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier que Maven est installé
$mavenInstalled = Get-Command mvn -ErrorAction SilentlyContinue
if (-not $mavenInstalled) {
    Write-Host "✗ Maven n'est pas installé ou n'est pas dans le PATH" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solutions :" -ForegroundColor Yellow
    Write-Host "1. Installer Maven : https://maven.apache.org/download.cgi" -ForegroundColor Yellow
    Write-Host "2. Ou utiliser Docker : docker compose -f docker-compose.dev.yml up backend" -ForegroundColor Yellow
    exit 1
}

Write-Host "✓ Maven est installé" -ForegroundColor Green
Write-Host ""

# Vérifier que nous sommes dans le bon répertoire
if (-not (Test-Path "backend-java/pom.xml")) {
    Write-Host "✗ Fichier backend-java/pom.xml non trouvé" -ForegroundColor Red
    Write-Host "Assurez-vous d'exécuter ce script depuis la racine du projet" -ForegroundColor Yellow
    exit 1
}

# Vérifier les services requis
Write-Host "Vérification des services requis..." -ForegroundColor Cyan
Write-Host ""

# MySQL
$mysqlRunning = $false
try {
    docker ps --filter "name=mysql" --format "{{.Names}}" | Out-Null
    $mysqlContainer = docker ps --filter "name=mysql" --format "{{.Status}}"
    if ($mysqlContainer -match "Up") {
        Write-Host "✓ MySQL est en cours d'exécution" -ForegroundColor Green
        $mysqlRunning = $true
    }
} catch {}

if (-not $mysqlRunning) {
    Write-Host "⚠ MySQL ne semble pas démarré" -ForegroundColor Yellow
    $startMysql = Read-Host "Voulez-vous démarrer MySQL maintenant ? (oui/non)"

    if ($startMysql -eq "oui") {
        Write-Host "Démarrage de MySQL..." -ForegroundColor Cyan
        docker compose up -d mysql
        Start-Sleep -Seconds 5
        Write-Host "✓ MySQL démarré" -ForegroundColor Green
    } else {
        Write-Host "⚠ Le backend pourrait ne pas démarrer sans MySQL" -ForegroundColor Yellow
    }
}

# Redis
$redisRunning = $false
try {
    docker ps --filter "name=redis" --format "{{.Names}}" | Out-Null
    $redisContainer = docker ps --filter "name=redis" --format "{{.Status}}"
    if ($redisContainer -match "Up") {
        Write-Host "✓ Redis est en cours d'exécution" -ForegroundColor Green
        $redisRunning = $true
    }
} catch {}

if (-not $redisRunning) {
    Write-Host "⚠ Redis ne semble pas démarré" -ForegroundColor Yellow
    $startRedis = Read-Host "Voulez-vous démarrer Redis maintenant ? (oui/non)"

    if ($startRedis -eq "oui") {
        Write-Host "Démarrage de Redis..." -ForegroundColor Cyan
        docker compose up -d redis
        Start-Sleep -Seconds 3
        Write-Host "✓ Redis démarré" -ForegroundColor Green
    }
}

# Keycloak
$keycloakRunning = $false
try {
    docker ps --filter "name=keycloak" --format "{{.Names}}" | Out-Null
    $keycloakContainer = docker ps --filter "name=keycloak" --format "{{.Status}}"
    if ($keycloakContainer -match "Up") {
        Write-Host "✓ Keycloak est en cours d'exécution" -ForegroundColor Green
        $keycloakRunning = $true
    }
} catch {}

if (-not $keycloakRunning) {
    Write-Host "⚠ Keycloak ne semble pas démarré" -ForegroundColor Yellow
    $startKeycloak = Read-Host "Voulez-vous démarrer Keycloak maintenant ? (oui/non)"

    if ($startKeycloak -eq "oui") {
        Write-Host "Démarrage de Keycloak..." -ForegroundColor Cyan
        Push-Location backend-java/src/main/docker
        docker compose -f keycloak.yml up -d
        Pop-Location
        Write-Host "✓ Keycloak démarré (prendra 30-60 secondes pour être prêt)" -ForegroundColor Green
    } else {
        Write-Host "⚠ L'authentification ne fonctionnera pas sans Keycloak" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Démarrage du Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si le port 8080 est déjà utilisé
$portUsed = netstat -ano | Select-String ":8080 " | Select-String "LISTENING"
if ($portUsed) {
    Write-Host "⚠ Le port 8080 est déjà utilisé" -ForegroundColor Yellow
    $portInfo = netstat -ano | Select-String ":8080 " | Select-String "LISTENING"
    Write-Host "Info: $portInfo" -ForegroundColor Gray
    Write-Host ""

    $killProcess = Read-Host "Voulez-vous tuer le processus sur le port 8080 ? (oui/non)"
    if ($killProcess -eq "oui") {
        # Extraire le PID
        $pid = ($portInfo -split '\s+')[-1]
        Write-Host "Arrêt du processus PID $pid..." -ForegroundColor Yellow
        taskkill /PID $pid /F
        Start-Sleep -Seconds 2
    } else {
        Write-Host "Le backend ne pourra pas démarrer sur le port 8080" -ForegroundColor Red
        exit 1
    }
}

Write-Host "Changement de répertoire vers backend-java..." -ForegroundColor Cyan
Set-Location backend-java

Write-Host ""
Write-Host "Compilation et démarrage du backend avec Maven..." -ForegroundColor Cyan
Write-Host "Cela peut prendre 30-60 secondes..." -ForegroundColor Gray
Write-Host ""
Write-Host "--- Logs Backend ---" -ForegroundColor Yellow
Write-Host ""

# Démarrer le backend
mvn spring-boot:run

# Si le script continue après l'arrêt du backend
Write-Host ""
Write-Host "Backend arrêté." -ForegroundColor Yellow
