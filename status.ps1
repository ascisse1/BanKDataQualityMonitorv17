# Script de Vérification du Statut BDQM
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  BDQM Application - Statut Actuel" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier Docker
Write-Host "DOCKER" -ForegroundColor Yellow
$dockerRunning = docker ps 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  Status: " -NoNewline -ForegroundColor Gray
    Write-Host "Actif" -ForegroundColor Green
    
    # Vérifier les conteneurs BDQM
    $containers = @("mysql", "keycloak", "redis")
    foreach ($container in $containers) {
        $containerStatus = docker ps --filter "name=$container" --format "{{.Names}}" 2>&1
        if ($containerStatus -like "*$container*") {
            Write-Host "  $container`: " -NoNewline -ForegroundColor Gray
            Write-Host "Running" -ForegroundColor Green
        } else {
            Write-Host "  $container`: " -NoNewline -ForegroundColor Gray
            Write-Host "Stopped" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  Status: " -NoNewline -ForegroundColor Gray
    Write-Host "Non disponible" -ForegroundColor Red
}
Write-Host ""

# Vérifier les ports
Write-Host "PORTS" -ForegroundColor Yellow
$ports = @{
    "3306" = "MySQL"
    "6379" = "Redis"
    "8080" = "Backend Spring Boot"
    "9083" = "Keycloak"
    "5174" = "Frontend React"
}

foreach ($port in $ports.Keys) {
    $portInUse = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($portInUse) {
        Write-Host "  $port ($($ports[$port])): " -NoNewline -ForegroundColor Gray
        Write-Host "En cours d'utilisation" -ForegroundColor Green
    } else {
        Write-Host "  $port ($($ports[$port])): " -NoNewline -ForegroundColor Gray
        Write-Host "Libre" -ForegroundColor Yellow
    }
}
Write-Host ""

# Vérifier la configuration
Write-Host "CONFIGURATION" -ForegroundColor Yellow
if (Test-Path ".env") {
    Write-Host "  .env: " -NoNewline -ForegroundColor Gray
    Write-Host "Present" -ForegroundColor Green
    
    # Lire les credentials MySQL
    $envContent = Get-Content ".env" | Select-String "DB_USER|DB_PASSWORD|DB_NAME"
    if ($envContent -match "DB_USER=bdqm" -and $envContent -match "DB_PASSWORD=bdqm" -and $envContent -match "DB_NAME=bdqm") {
        Write-Host "  MySQL credentials: " -NoNewline -ForegroundColor Gray
        Write-Host "Corrects (bdqm/bdqm/bdqm)" -ForegroundColor Green
    } else {
        Write-Host "  MySQL credentials: " -NoNewline -ForegroundColor Gray
        Write-Host "A verifier" -ForegroundColor Yellow
    }
} else {
    Write-Host "  .env: " -NoNewline -ForegroundColor Gray
    Write-Host "Manquant" -ForegroundColor Red
}
Write-Host ""

# Résumé
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RECOMMANDATION" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$mysqlRunning = docker ps --filter "name=mysql" --format "{{.Names}}" 2>&1
$keycloakRunning = docker ps --filter "name=keycloak" --format "{{.Names}}" 2>&1
$redisRunning = docker ps --filter "name=redis" --format "{{.Names}}" 2>&1

$backendPort = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
$frontendPort = Get-NetTCPConnection -LocalPort 5174 -ErrorAction SilentlyContinue

if ($mysqlRunning -and $keycloakRunning -and $redisRunning) {
    if ($backendPort -and $frontendPort) {
        Write-Host "Tous les services sont actifs!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Ouvrez votre navigateur:" -ForegroundColor White
        Write-Host "  http://localhost:5174" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Connexion:" -ForegroundColor White
        Write-Host "  Email:    admin@bsic.ci" -ForegroundColor Gray
        Write-Host "  Password: admin123" -ForegroundColor Gray
    } elseif ($backendPort) {
        Write-Host "Services Docker actifs, Backend actif" -ForegroundColor Green
        Write-Host "Demarrez le frontend:" -ForegroundColor Yellow
        Write-Host "  npm run dev" -ForegroundColor White
    } else {
        Write-Host "Services Docker actifs" -ForegroundColor Green
        Write-Host "Demarrez le backend puis le frontend:" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Terminal 1:" -ForegroundColor Cyan
        Write-Host "  cd backend-java" -ForegroundColor White
        Write-Host '  mvn spring-boot:run "-Dspring-boot.run.profiles=dev"' -ForegroundColor White
        Write-Host ""
        Write-Host "Terminal 2:" -ForegroundColor Cyan
        Write-Host "  npm run dev" -ForegroundColor White
    }
} else {
    Write-Host "Demarrez l'application complete:" -ForegroundColor Yellow
    Write-Host "  .\start-application.ps1" -ForegroundColor White
    Write-Host ""
    Write-Host "Ou manuellement:" -ForegroundColor Yellow
    Write-Host "  cd backend-java" -ForegroundColor White
    Write-Host "  docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor White
    Write-Host "  cd .." -ForegroundColor White
    Write-Host "  .\init-docker-mysql.ps1" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Pour plus d'informations:" -ForegroundColor Gray
Write-Host "  .\status.ps1              - Ce script" -ForegroundColor White
Write-Host "  .\start-application.ps1   - Demarrage automatique" -ForegroundColor White
Write-Host "  .\test-keycloak.ps1       - Test authentification" -ForegroundColor White
Write-Host "  LISEZ_MOI_EN_PREMIER.md   - Documentation" -ForegroundColor White
Write-Host ""
