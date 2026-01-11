# Script de Démarrage Complet - BDQM Application
# Ce script démarre tous les composants nécessaires

param(
    [switch]$SkipMySQLStop = $false
)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  BDQM Application - Démarrage Complet  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Fonction pour vérifier si une commande existe
function Test-Command($cmdname) {
    return [bool](Get-Command -Name $cmdname -ErrorAction SilentlyContinue)
}

# Étape 0: Vérifications préalables
Write-Host "0. Vérifications préalables..." -ForegroundColor Yellow
Write-Host ""

if (-not (Test-Command docker)) {
    Write-Host "   ERREUR : Docker n'est pas installé ou pas dans PATH" -ForegroundColor Red
    Write-Host "   Installez Docker Desktop et réessayez" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Command mvn)) {
    Write-Host "   ERREUR : Maven n'est pas installé ou pas dans PATH" -ForegroundColor Red
    Write-Host "   Installez Maven et réessayez" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Command npm)) {
    Write-Host "   ERREUR : Node.js/npm n'est pas installé ou pas dans PATH" -ForegroundColor Red
    Write-Host "   Installez Node.js et réessayez" -ForegroundColor Yellow
    exit 1
}

Write-Host "   Docker:  OK" -ForegroundColor Green
Write-Host "   Maven:   OK" -ForegroundColor Green
Write-Host "   Node.js: OK" -ForegroundColor Green
Write-Host ""

# Étape 1: Arrêter MySQL local (si demandé)
if (-not $SkipMySQLStop) {
    Write-Host "1. Arrêt du MySQL local (si présent)..." -ForegroundColor Yellow
    $mysqlService = Get-Service | Where-Object { $_.Name -like '*mysql*' -and $_.Status -eq 'Running' }
    if ($mysqlService) {
        Write-Host "   Service MySQL local détecté: $($mysqlService.DisplayName)" -ForegroundColor Yellow
        Write-Host "   Tentative d'arrêt..." -ForegroundColor Gray
        try {
            Stop-Service -Name $mysqlService.Name -Force -ErrorAction Stop
            Write-Host "   MySQL local arrêté" -ForegroundColor Green
        } catch {
            Write-Host "   AVERTISSEMENT : Impossible d'arrêter MySQL (nécessite des droits admin)" -ForegroundColor Yellow
            Write-Host "   Continuez si Docker MySQL utilise un port différent" -ForegroundColor Gray
        }
    } else {
        Write-Host "   Aucun service MySQL local actif" -ForegroundColor Green
    }
    Write-Host ""
} else {
    Write-Host "1. Arrêt de MySQL local ignoré (--SkipMySQLStop)" -ForegroundColor Gray
    Write-Host ""
}

# Étape 2: Démarrer Docker Compose
Write-Host "2. Démarrage des services Docker..." -ForegroundColor Yellow
Set-Location backend-java
$dockerComposeOutput = docker-compose -f src/main/docker/services.yml up -d 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Services Docker démarrés" -ForegroundColor Green
    
    # Afficher les conteneurs
    Write-Host ""
    Write-Host "   Conteneurs actifs:" -ForegroundColor Gray
    docker ps --filter "name=bdqm" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | ForEach-Object {
        Write-Host "   $_" -ForegroundColor Gray
    }
} else {
    Write-Host "   ERREUR lors du démarrage Docker Compose" -ForegroundColor Red
    Write-Host "   $dockerComposeOutput" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Étape 3: Initialiser MySQL
Write-Host "3. Initialisation de MySQL Docker..." -ForegroundColor Yellow
Set-Location ..
& .\init-docker-mysql.ps1
if ($LASTEXITCODE -ne 0) {
    Write-Host "   ERREUR lors de l'initialisation MySQL" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Étape 4: Informations pour démarrer le backend
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SERVICES DOCKER PRÊTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configuration MySQL Docker:" -ForegroundColor White
Write-Host "  Host:     localhost" -ForegroundColor Gray
Write-Host "  Port:     3306" -ForegroundColor Gray
Write-Host "  Database: bdqm" -ForegroundColor Gray
Write-Host "  User:     bdqm" -ForegroundColor Gray
Write-Host "  Password: bdqm" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PROCHAINES ÉTAPES" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Ouvrez DEUX NOUVEAUX terminaux PowerShell:" -ForegroundColor White
Write-Host ""
Write-Host "Terminal 1 - Backend Spring Boot:" -ForegroundColor Cyan
Write-Host "  cd backend-java" -ForegroundColor White
Write-Host '  mvn spring-boot:run "-Dspring-boot.run.profiles=dev"' -ForegroundColor White
Write-Host ""
Write-Host "Terminal 2 - Frontend React:" -ForegroundColor Cyan
Write-Host "  npm run dev" -ForegroundColor White
Write-Host ""
Write-Host "Puis ouvrez votre navigateur:" -ForegroundColor Cyan
Write-Host "  http://localhost:5174" -ForegroundColor White
Write-Host ""
Write-Host "Connexion:" -ForegroundColor Cyan
Write-Host "  Email:    admin@bsic.ci" -ForegroundColor White
Write-Host "  Password: admin123" -ForegroundColor White
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Option: Démarrer automatiquement dans de nouveaux terminaux
$autoStart = Read-Host "Voulez-vous démarrer automatiquement le backend et frontend ? (o/N)"
if ($autoStart -eq "o" -or $autoStart -eq "O") {
    Write-Host ""
    Write-Host "Démarrage automatique..." -ForegroundColor Yellow
    Write-Host ""
    
    # Démarrer le backend dans un nouveau terminal
    Write-Host "Lancement du backend Spring Boot..." -ForegroundColor Gray
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\backend-java'; mvn spring-boot:run '-Dspring-boot.run.profiles=dev'"
    
    # Attendre un peu
    Start-Sleep -Seconds 3
    
    # Démarrer le frontend dans un nouveau terminal
    Write-Host "Lancement du frontend React..." -ForegroundColor Gray
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; npm run dev"
    
    Write-Host ""
    Write-Host "Backend et Frontend lancés dans de nouveaux terminaux" -ForegroundColor Green
    Write-Host "Attendez environ 30 secondes que tout démarre..." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Ensuite ouvrez: http://localhost:5174" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "Script terminé!" -ForegroundColor Green
