# Script de Démarrage - Utilisant MySQL LOCAL (pas Docker MySQL)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  BDQM - MySQL LOCAL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Cette configuration utilise votre MySQL local (port 3306)" -ForegroundColor Yellow
Write-Host "Docker ne lancera PAS de conteneur MySQL" -ForegroundColor Gray
Write-Host ""

# Vérifications préalables
Write-Host "0. Verifications prealables..." -ForegroundColor Yellow
Write-Host ""

$checks = @(
    @{Name="Docker"; Command="docker --version"},
    @{Name="Maven"; Command="mvn --version"},
    @{Name="Node.js"; Command="node --version"}
)

$allChecksOk = $true
foreach ($check in $checks) {
    $result = try { Invoke-Expression $check.Command 2>&1 | Out-Null; $true } catch { $false }
    $status = if ($result) { "OK" } else { "ERREUR"; $allChecksOk = $false }
    $color = if ($result) { "Green" } else { "Red" }
    Write-Host "   $($check.Name): " -NoNewline
    Write-Host $status -ForegroundColor $color
}

if (-not $allChecksOk) {
    Write-Host ""
    Write-Host "ERREUR: Certains outils requis sont manquants" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Vérifier que MySQL local fonctionne
Write-Host "1. Verification MySQL local..." -ForegroundColor Yellow
$mysqlService = Get-Service -Name MySQL80 -ErrorAction SilentlyContinue
if (-not $mysqlService) {
    Write-Host "   ERREUR: Service MySQL80 introuvable" -ForegroundColor Red
    Write-Host "   Assurez-vous que MySQL est installe localement" -ForegroundColor Gray
    exit 1
}

if ($mysqlService.Status -ne 'Running') {
    Write-Host "   MySQL local arrete, tentative de demarrage..." -ForegroundColor Yellow
    try {
        Start-Service -Name MySQL80
        Write-Host "   MySQL local demarre" -ForegroundColor Green
    } catch {
        Write-Host "   ERREUR: Impossible de demarrer MySQL (droits admin requis)" -ForegroundColor Red
        Write-Host "   Demarrez MySQL manuellement ou executez ce script en admin" -ForegroundColor Gray
        exit 1
    }
} else {
    Write-Host "   MySQL local deja en cours d'execution" -ForegroundColor Green
}
Write-Host ""

# Configuration de l'environnement
Write-Host "2. Configuration de l'environnement..." -ForegroundColor Yellow
if (Test-Path ".env.mysql-local") {
    Copy-Item ".env.mysql-local" ".env" -Force
    Write-Host "   Fichier .env configure pour MySQL local" -ForegroundColor Green
} else {
    Write-Host "   ERREUR: .env.mysql-local introuvable" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Arrêter le conteneur MySQL Docker s'il existe
Write-Host "3. Arret du conteneur MySQL Docker (si present)..." -ForegroundColor Yellow
$mysqlContainer = docker ps -q --filter "name=mysql" 2>&1
if ($mysqlContainer) {
    docker stop $mysqlContainer 2>&1 | Out-Null
    docker rm $mysqlContainer 2>&1 | Out-Null
    Write-Host "   Conteneur MySQL Docker arrete" -ForegroundColor Green
} else {
    Write-Host "   Aucun conteneur MySQL Docker actif" -ForegroundColor Gray
}
Write-Host ""

# Démarrer services Docker (sans MySQL)
Write-Host "4. Demarrage des services Docker (Keycloak + Redis)..." -ForegroundColor Yellow
Set-Location backend-java

# Arrêter tous les conteneurs existants
docker-compose -f src/main/docker/services.yml down 2>&1 | Out-Null

# Démarrer uniquement Keycloak et Redis
$output = docker-compose -f src/main/docker/services-sans-mysql.yml up -d 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Services Docker demarres (sans MySQL)" -ForegroundColor Green
    Write-Host ""
    Write-Host "   Conteneurs actifs:" -ForegroundColor Gray
    docker ps --filter "name=bdqm" --format "table {{.Names}}\t{{.Status}}" | ForEach-Object {
        Write-Host "   $_" -ForegroundColor Gray
    }
} else {
    Write-Host "   ERREUR lors du demarrage Docker:" -ForegroundColor Red
    Write-Host "   $output" -ForegroundColor Red
    Set-Location ..
    exit 1
}
Write-Host ""

Set-Location ..

# Créer la base de données si elle n'existe pas
Write-Host "5. Initialisation de la base de donnees locale..." -ForegroundColor Yellow
$mysqlCommand = "mysql -u root -pbdqm -e `"CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`""
try {
    Invoke-Expression $mysqlCommand 2>&1 | Out-Null
    Write-Host "   Base de donnees 'bdqm' prete" -ForegroundColor Green
} catch {
    Write-Host "   AVERTISSEMENT: Verifiez que MySQL local est accessible" -ForegroundColor Yellow
    Write-Host "   Commande: mysql -u root -pbdqm" -ForegroundColor Gray
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SERVICES PRETS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configuration MySQL LOCAL:" -ForegroundColor White
Write-Host "  Host:     localhost" -ForegroundColor Gray
Write-Host "  Port:     3306" -ForegroundColor Gray
Write-Host "  Database: bdqm" -ForegroundColor Gray
Write-Host "  User:     root" -ForegroundColor Gray
Write-Host "  Password: bdqm" -ForegroundColor Gray
Write-Host ""
Write-Host "Services Docker:" -ForegroundColor White
Write-Host "  - Keycloak (port 9083)" -ForegroundColor Gray
Write-Host "  - Redis (port 6379)" -ForegroundColor Gray
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PROCHAINES ETAPES" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Terminal 1 - Backend Spring Boot:" -ForegroundColor Cyan
Write-Host "  cd backend-java" -ForegroundColor White
Write-Host '  mvn spring-boot:run "-Dspring-boot.run.profiles=local"' -ForegroundColor White
Write-Host ""
Write-Host "Terminal 2 - Frontend React:" -ForegroundColor Cyan
Write-Host "  npm run dev" -ForegroundColor White
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$autoStart = Read-Host "Voulez-vous demarrer automatiquement le backend et frontend ? (o/N)"
if ($autoStart -eq "o" -or $autoStart -eq "O") {
    Write-Host ""
    Write-Host "Demarrage automatique..." -ForegroundColor Yellow
    Write-Host ""
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\backend-java'; mvn spring-boot:run '-Dspring-boot.run.profiles=local'"
    Start-Sleep -Seconds 3
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; npm run dev"
    
    Write-Host "Backend et Frontend lances" -ForegroundColor Green
    Write-Host "Attendez ~30 secondes puis ouvrez: http://localhost:5174" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "Script termine!" -ForegroundColor Green
