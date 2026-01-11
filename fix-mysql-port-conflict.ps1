# Script de Résolution du Conflit de Port MySQL
# Détecte et propose des solutions pour le conflit sur le port 3306

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Diagnostic du Conflit de Port MySQL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Étape 1: Trouver qui utilise le port 3306
Write-Host "1. Recherche du processus utilisant le port 3306..." -ForegroundColor Yellow
Write-Host ""

$port3306 = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue

if ($port3306) {
    Write-Host "   Port 3306 est utilisé par:" -ForegroundColor Red
    foreach ($conn in $port3306) {
        $process = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
        if ($process) {
            Write-Host "   - Processus: $($process.ProcessName) (PID: $($process.Id))" -ForegroundColor Yellow
            Write-Host "     Path: $($process.Path)" -ForegroundColor Gray
        }
    }
    Write-Host ""
} else {
    Write-Host "   ✓ Port 3306 est libre" -ForegroundColor Green
    Write-Host ""
}

# Étape 2: Vérifier les services MySQL
Write-Host "2. Vérification des services MySQL Windows..." -ForegroundColor Yellow
Write-Host ""

$mysqlServices = Get-Service | Where-Object { $_.Name -like '*mysql*' -or $_.DisplayName -like '*mysql*' -or $_.DisplayName -like '*MariaDB*' }

if ($mysqlServices) {
    Write-Host "   Services MySQL détectés:" -ForegroundColor Yellow
    foreach ($service in $mysqlServices) {
        $status = if ($service.Status -eq 'Running') { 'Running' } else { 'Stopped' }
        $color = if ($service.Status -eq 'Running') { 'Red' } else { 'Green' }
        Write-Host "   - $($service.DisplayName) [$($service.Name)]: $status" -ForegroundColor $color
    }
    Write-Host ""
} else {
    Write-Host "   ✓ Aucun service MySQL Windows détecté" -ForegroundColor Green
    Write-Host ""
}

# Étape 3: Solutions proposées
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SOLUTIONS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if ($port3306 -or ($mysqlServices | Where-Object { $_.Status -eq 'Running' })) {
    Write-Host "Le port 3306 est occupé. Choisissez une solution:" -ForegroundColor Yellow
    Write-Host ""

    Write-Host "OPTION 1 (RECOMMANDÉ) : Arrêter temporairement le service MySQL local" -ForegroundColor Cyan
    Write-Host "  Cette option arrête votre MySQL local pour libérer le port 3306." -ForegroundColor Gray
    Write-Host "  Le conteneur Docker MySQL pourra alors démarrer." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Commandes (Exécuter PowerShell en ADMINISTRATEUR):" -ForegroundColor White

    if ($mysqlServices) {
        foreach ($service in $mysqlServices | Where-Object { $_.Status -eq 'Running' }) {
            Write-Host "    Stop-Service -Name '$($service.Name)' -Force" -ForegroundColor Yellow
        }
    }

    Write-Host ""
    Write-Host "  Après l'arrêt, relancez Docker Compose:" -ForegroundColor Gray
    Write-Host "    cd backend-java" -ForegroundColor Yellow
    Write-Host "    docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor Yellow
    Write-Host ""

    Write-Host "OPTION 2 : Changer le port du conteneur Docker MySQL" -ForegroundColor Cyan
    Write-Host "  Cette option utilise un port différent pour le conteneur MySQL." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  1. Éditez: backend-java/src/main/docker/mysql.yml" -ForegroundColor White
    Write-Host "     Changez 'ports:' de '3306:3306' vers '3307:3306'" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  2. Éditez: .env" -ForegroundColor White
    Write-Host "     Changez 'DB_PORT=3306' vers 'DB_PORT=3307'" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  3. Relancez Docker Compose:" -ForegroundColor White
    Write-Host "     cd backend-java" -ForegroundColor Yellow
    Write-Host "     docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor Yellow
    Write-Host ""

    Write-Host "OPTION 3 : Utiliser votre MySQL local (Sans Docker)" -ForegroundColor Cyan
    Write-Host "  Cette option utilise votre MySQL existant au lieu du conteneur." -ForegroundColor Gray
    Write-Host ""
    Write-Host "  1. Gardez votre MySQL local en cours d'exécution" -ForegroundColor White
    Write-Host ""
    Write-Host "  2. Créez la base de données:" -ForegroundColor White
    Write-Host "     mysql -u root -p -e 'CREATE DATABASE IF NOT EXISTS bank_data_quality;'" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  3. Démarrez seulement Keycloak et Redis:" -ForegroundColor White
    Write-Host "     cd backend-java" -ForegroundColor Yellow
    Write-Host "     docker-compose -f src/main/docker/services.yml up -d keycloak redis" -ForegroundColor Yellow
    Write-Host ""

} else {
    Write-Host "✓ Aucun conflit détecté. Vous pouvez démarrer MySQL Docker." -ForegroundColor Green
    Write-Host ""
    Write-Host "Commandes:" -ForegroundColor White
    Write-Host "  cd backend-java" -ForegroundColor Yellow
    Write-Host "  docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "DÉMARRAGE APRÈS RÉSOLUTION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Services Docker (si Option 1 ou 2):" -ForegroundColor Yellow
Write-Host "   cd backend-java" -ForegroundColor White
Write-Host "   docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor White
Write-Host ""
Write-Host "2. Backend Spring Boot:" -ForegroundColor Yellow
Write-Host "   cd backend-java" -ForegroundColor White
Write-Host '   mvn spring-boot:run "-Dspring-boot.run.profiles=dev"' -ForegroundColor White
Write-Host ""
Write-Host "3. Vérification:" -ForegroundColor Yellow
Write-Host "   .\test-keycloak.ps1" -ForegroundColor White
Write-Host ""
Write-Host "4. Frontend:" -ForegroundColor Yellow
Write-Host "   npm run dev" -ForegroundColor White
Write-Host ""
