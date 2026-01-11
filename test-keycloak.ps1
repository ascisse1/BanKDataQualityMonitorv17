# Script de test de connexion Keycloak
# Vérifie que Keycloak est accessible et que le realm bsic-bank existe

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test de Connexion Keycloak" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$keycloakUrl = "http://localhost:9083"
$realmUrl = "$keycloakUrl/realms/bsic-bank"

# Test 1: Connexion à Keycloak
Write-Host "1. Test de connexion à Keycloak..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$keycloakUrl/" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    Write-Host "   ✓ Keycloak est accessible sur $keycloakUrl" -ForegroundColor Green
} catch {
    Write-Host "   ✗ ERREUR: Keycloak n'est pas accessible" -ForegroundColor Red
    Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution: Démarrez Keycloak avec Docker Compose:" -ForegroundColor Yellow
    Write-Host "  cd backend-java" -ForegroundColor White
    Write-Host "  docker-compose -f src/main/docker/services.yml up -d keycloak" -ForegroundColor White
    exit 1
}

# Test 2: Vérification du realm
Write-Host ""
Write-Host "2. Test du realm 'bsic-bank'..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$realmUrl/.well-known/openid-configuration" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    $config = $response.Content | ConvertFrom-Json
    Write-Host "   ✓ Realm 'bsic-bank' configuré correctement" -ForegroundColor Green
    Write-Host "   - Issuer: $($config.issuer)" -ForegroundColor Gray
    Write-Host "   - Authorization endpoint: $($config.authorization_endpoint)" -ForegroundColor Gray
} catch {
    Write-Host "   ✗ ERREUR: Le realm 'bsic-bank' n'existe pas" -ForegroundColor Red
    Write-Host "   Message: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution: Importez le realm avec Docker Compose:" -ForegroundColor Yellow
    Write-Host "  cd backend-java" -ForegroundColor White
    Write-Host "  docker-compose -f src/main/docker/services.yml down" -ForegroundColor White
    Write-Host "  docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor White
    exit 1
}

# Test 3: Vérification du backend Spring Boot
Write-Host ""
Write-Host "3. Test du backend Spring Boot..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/auth/info" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    Write-Host "   ✓ Backend Spring Boot accessible" -ForegroundColor Green
} catch {
    Write-Host "   ✗ ERREUR: Backend Spring Boot non accessible" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution: Démarrez le backend:" -ForegroundColor Yellow
    Write-Host "  cd backend-java" -ForegroundColor White
    Write-Host '  mvn spring-boot:run -DskipTests' -ForegroundColor White
    exit 1
}

# Résumé
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TOUS LES TESTS RÉUSSIS !" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Utilisateurs de test disponibles:" -ForegroundColor Yellow
Write-Host "  Admin:   admin@bsic.ci / admin123" -ForegroundColor White
Write-Host "  Auditor: auditor@bsic.ci / auditor123" -ForegroundColor White
Write-Host "  Agency:  agency1@bsic.ci / agency123" -ForegroundColor White
Write-Host ""
Write-Host "URLs importantes:" -ForegroundColor Yellow
Write-Host "  Frontend:  http://localhost:5174" -ForegroundColor White
Write-Host "  Backend:   http://localhost:8080/api" -ForegroundColor White
Write-Host "  Keycloak:  http://localhost:9083" -ForegroundColor White
Write-Host ""
Write-Host "Démarrez le frontend avec: npm run dev" -ForegroundColor Cyan
