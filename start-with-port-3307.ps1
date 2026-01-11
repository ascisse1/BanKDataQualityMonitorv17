# Script de Démarrage - MySQL sur Port 3307 (Sans conflit avec MySQL local)

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  BDQM - Demarrage Port 3307" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Cette version utilise le port 3307 pour MySQL Docker" -ForegroundColor Yellow
Write-Host "Votre MySQL local (port 3306) peut rester actif" -ForegroundColor Gray
Write-Host ""

# Vérifier Docker
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "ERREUR: Docker non installe" -ForegroundColor Red
    exit 1
}

Write-Host "1. Configuration de l'environnement..." -ForegroundColor Yellow

# Copier .env.port3307 vers .env
if (Test-Path ".env.port3307") {
    Copy-Item ".env.port3307" ".env" -Force
    Write-Host "   Fichier .env configure pour le port 3307" -ForegroundColor Green
} else {
    Write-Host "   ERREUR: .env.port3307 introuvable" -ForegroundColor Red
    exit 1
}
Write-Host ""

Write-Host "2. Demarrage des services Docker (port 3307)..." -ForegroundColor Yellow
Set-Location backend-java

# Arrêter les conteneurs existants si présents
docker-compose -f src/main/docker/services.yml down 2>&1 | Out-Null

# Démarrer avec la config port 3307
$output = docker-compose -f src/main/docker/services-3307.yml up -d 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Services Docker demarres avec succes" -ForegroundColor Green
    Write-Host ""
    Write-Host "   Conteneurs actifs:" -ForegroundColor Gray
    docker ps --filter "name=bdqm" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | ForEach-Object {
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

Write-Host "3. Attente du demarrage de MySQL..." -ForegroundColor Yellow
$maxRetries = 30
$retries = 0
$mysqlReady = $false

while ($retries -lt $maxRetries) {
    $containerName = docker ps --filter "name=mysql" --format "{{.Names}}" 2>&1
    if ($containerName) {
        $healthCheck = docker exec $containerName mysqladmin ping -h localhost -u bdqm -pbdqm 2>&1
        if ($healthCheck -like "*mysqld is alive*") {
            Write-Host "   MySQL pret (port 3307)" -ForegroundColor Green
            $mysqlReady = $true
            break
        }
    }
    $retries++
    Write-Host "   Tentative $retries/$maxRetries..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
}

if (-not $mysqlReady) {
    Write-Host "   ERREUR: MySQL n'a pas demarre" -ForegroundColor Red
    exit 1
}
Write-Host ""

Write-Host "4. Initialisation de la base de donnees..." -ForegroundColor Yellow
$containerName = docker ps --filter "name=mysql" --format "{{.Names}}" 2>&1
docker exec $containerName mysql -u bdqm -pbdqm -e "CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>&1 | Out-Null
docker exec $containerName mysql -u root -pbdqm -e "GRANT ALL PRIVILEGES ON bdqm.* TO 'bdqm'@'%'; FLUSH PRIVILEGES;" 2>&1 | Out-Null
Write-Host "   Base de donnees initialisee" -ForegroundColor Green
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  SERVICES DOCKER PRETS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configuration MySQL Docker:" -ForegroundColor White
Write-Host "  Host:     localhost" -ForegroundColor Gray
Write-Host "  Port:     3307 (au lieu de 3306)" -ForegroundColor Yellow
Write-Host "  Database: bdqm" -ForegroundColor Gray
Write-Host "  User:     bdqm" -ForegroundColor Gray
Write-Host "  Password: bdqm" -ForegroundColor Gray
Write-Host ""
Write-Host "Votre MySQL local (port 3306) peut rester actif" -ForegroundColor Green
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PROCHAINES ETAPES" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Terminal 1 - Backend Spring Boot:" -ForegroundColor Cyan
Write-Host "  cd backend-java" -ForegroundColor White
Write-Host '  mvn spring-boot:run "-Dspring-boot.run.profiles=dev-3307"' -ForegroundColor White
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
    
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD\backend-java'; mvn spring-boot:run '-Dspring-boot.run.profiles=dev-3307'"
    Start-Sleep -Seconds 3
    Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; npm run dev"
    
    Write-Host "Backend et Frontend lances" -ForegroundColor Green
    Write-Host "Attendez ~30 secondes puis ouvrez: http://localhost:5174" -ForegroundColor Cyan
    Write-Host ""
}

Write-Host "Script termine!" -ForegroundColor Green
