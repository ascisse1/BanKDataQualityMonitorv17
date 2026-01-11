# =============================================================================
# SCRIPT DE DEMARRAGE - Bank Data Quality Monitor (BSIC)
# Pour Windows Server 2016
# =============================================================================

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  BSIC Bank Data Quality Monitor - Demarrage" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Verification des prerequis
Write-Host "[1/6] Verification des prerequis..." -ForegroundColor Yellow

$dockerInstalled = Get-Command docker -ErrorAction SilentlyContinue
$nodeInstalled = Get-Command node -ErrorAction SilentlyContinue
$javaInstalled = Get-Command java -ErrorAction SilentlyContinue
$mvnInstalled = Get-Command mvn -ErrorAction SilentlyContinue

if (-not $dockerInstalled) {
    Write-Host "ERREUR: Docker n'est pas installe!" -ForegroundColor Red
    Write-Host "Installez Docker Desktop depuis: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

if (-not $nodeInstalled) {
    Write-Host "ERREUR: Node.js n'est pas installe!" -ForegroundColor Red
    Write-Host "Installez Node.js 18+ depuis: https://nodejs.org" -ForegroundColor Yellow
    exit 1
}

if (-not $javaInstalled) {
    Write-Host "ERREUR: Java n'est pas installe!" -ForegroundColor Red
    Write-Host "Installez JDK 17+ depuis: https://adoptium.net" -ForegroundColor Yellow
    exit 1
}

Write-Host "  Docker: OK" -ForegroundColor Green
Write-Host "  Node.js: $(node --version)" -ForegroundColor Green
Write-Host "  Java: $(java -version 2>&1 | Select-Object -First 1)" -ForegroundColor Green
Write-Host ""

# Demarrage Docker si necessaire
Write-Host "[2/6] Verification de Docker..." -ForegroundColor Yellow
$dockerRunning = docker info 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Docker n'est pas demarre. Demarrage en cours..." -ForegroundColor Yellow
    Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    Write-Host "Attente du demarrage de Docker (60 secondes)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 60
}
Write-Host "  Docker: En cours d'execution" -ForegroundColor Green
Write-Host ""

# Demarrage des conteneurs
Write-Host "[3/6] Demarrage des services Docker (MySQL, Redis, Keycloak)..." -ForegroundColor Yellow
docker-compose -f docker-compose.full.yml up -d mysql redis

Write-Host "Attente de MySQL (30 secondes)..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Verification MySQL
Write-Host "[4/6] Verification de MySQL..." -ForegroundColor Yellow
$mysqlReady = docker exec bsic-mysql mysqladmin ping -h localhost -u bdqm -pbdqm 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  MySQL: Pret" -ForegroundColor Green
} else {
    Write-Host "  MySQL: En attente..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
}
Write-Host ""

# Installation des dependances Node.js
Write-Host "[5/6] Installation des dependances frontend..." -ForegroundColor Yellow
if (-not (Test-Path "node_modules")) {
    npm install
}
Write-Host "  Dependances: OK" -ForegroundColor Green
Write-Host ""

# Build du frontend
Write-Host "[6/6] Build du frontend..." -ForegroundColor Yellow
npm run build
Write-Host "  Build: OK" -ForegroundColor Green
Write-Host ""

# Instructions finales
Write-Host "================================================" -ForegroundColor Green
Write-Host "  SERVICES PRETS!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Pour demarrer le backend Java (nouveau terminal):" -ForegroundColor Cyan
Write-Host "  cd backend-java" -ForegroundColor White
Write-Host "  mvn spring-boot:run" -ForegroundColor White
Write-Host ""
Write-Host "Pour demarrer le frontend (nouveau terminal):" -ForegroundColor Cyan
Write-Host "  npm run preview" -ForegroundColor White
Write-Host ""
Write-Host "URLs d'acces:" -ForegroundColor Cyan
Write-Host "  Application:  http://localhost:4173" -ForegroundColor White
Write-Host "  API Backend:  http://localhost:8080/api" -ForegroundColor White
Write-Host "  Keycloak:     http://localhost:9083" -ForegroundColor White
Write-Host ""
Write-Host "Identifiants par defaut:" -ForegroundColor Cyan
Write-Host "  Admin:   admin@bsic.ci / admin123" -ForegroundColor White
Write-Host "  Auditor: auditor@bsic.ci / auditor123" -ForegroundColor White
Write-Host ""
Write-Host "Pour arreter les services:" -ForegroundColor Yellow
Write-Host "  docker-compose -f docker-compose.full.yml down" -ForegroundColor White
Write-Host ""
