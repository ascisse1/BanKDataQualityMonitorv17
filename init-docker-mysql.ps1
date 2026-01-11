# Script d'initialisation de MySQL Docker pour BDQM
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Initialisation MySQL Docker" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier que Docker est en cours d'exécution
Write-Host "1. Vérification de Docker..." -ForegroundColor Yellow
$dockerRunning = docker ps 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "   ERREUR : Docker n'est pas en cours d'exécution" -ForegroundColor Red
    Write-Host "   Démarrez Docker Desktop et réessayez" -ForegroundColor Yellow
    exit 1
}
Write-Host "   Docker est actif" -ForegroundColor Green
Write-Host ""

# Vérifier que le conteneur MySQL est en cours d'exécution
Write-Host "2. Vérification du conteneur MySQL..." -ForegroundColor Yellow
$mysqlContainer = docker ps --filter "name=mysql" --format "{{.Names}}" 2>&1
if ($mysqlContainer -like "*mysql*") {
    Write-Host "   Conteneur MySQL trouvé: $mysqlContainer" -ForegroundColor Green
} else {
    Write-Host "   ERREUR : Aucun conteneur MySQL en cours d'exécution" -ForegroundColor Red
    Write-Host "   Démarrez Docker Compose:" -ForegroundColor Yellow
    Write-Host "     cd backend-java" -ForegroundColor White
    Write-Host "     docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor White
    exit 1
}
Write-Host ""

# Attendre que MySQL soit prêt
Write-Host "3. Attente que MySQL soit prêt..." -ForegroundColor Yellow
$maxRetries = 30
$retries = 0
while ($retries -lt $maxRetries) {
    $healthCheck = docker exec $mysqlContainer mysqladmin ping -h localhost -u bdqm -pbdqm 2>&1
    if ($healthCheck -like "*mysqld is alive*") {
        Write-Host "   MySQL est prêt" -ForegroundColor Green
        break
    }
    $retries++
    Write-Host "   Tentative $retries/$maxRetries..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
}

if ($retries -eq $maxRetries) {
    Write-Host "   ERREUR : MySQL n'a pas démarré dans le délai imparti" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Vérifier la connexion
Write-Host "4. Test de connexion MySQL..." -ForegroundColor Yellow
$testConnection = docker exec $mysqlContainer mysql -u bdqm -pbdqm -e "SELECT 1" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Connexion réussie" -ForegroundColor Green
} else {
    Write-Host "   ERREUR de connexion" -ForegroundColor Red
    Write-Host "   $testConnection" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Créer la base de données si elle n'existe pas
Write-Host "5. Vérification de la base de données..." -ForegroundColor Yellow
docker exec $mysqlContainer mysql -u bdqm -pbdqm -e "CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Base de données 'bdqm' vérifiée/créée" -ForegroundColor Green
} else {
    Write-Host "   ERREUR lors de la création de la base" -ForegroundColor Red
}
Write-Host ""

# Afficher les bases de données
Write-Host "6. Bases de données disponibles:" -ForegroundColor Yellow
docker exec $mysqlContainer mysql -u bdqm -pbdqm -e "SHOW DATABASES;" 2>&1
Write-Host ""

# Donner les permissions complètes à l'utilisateur bdqm
Write-Host "7. Configuration des permissions..." -ForegroundColor Yellow
docker exec $mysqlContainer mysql -u root -pbdqm -e "GRANT ALL PRIVILEGES ON bdqm.* TO 'bdqm'@'%'; FLUSH PRIVILEGES;" 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "   Permissions configurées pour l'utilisateur 'bdqm'" -ForegroundColor Green
} else {
    Write-Host "   AVERTISSEMENT : Impossible de configurer les permissions" -ForegroundColor Yellow
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "INITIALISATION TERMINÉE" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Configuration MySQL Docker:" -ForegroundColor White
Write-Host "  Host:     localhost" -ForegroundColor Gray
Write-Host "  Port:     3306" -ForegroundColor Gray
Write-Host "  Database: bdqm" -ForegroundColor Gray
Write-Host "  User:     bdqm" -ForegroundColor Gray
Write-Host "  Password: bdqm" -ForegroundColor Gray
Write-Host ""
Write-Host "Prochaines étapes:" -ForegroundColor Yellow
Write-Host "  1. cd backend-java" -ForegroundColor White
Write-Host '  2. mvn spring-boot:run "-Dspring-boot.run.profiles=dev"' -ForegroundColor White
Write-Host ""
