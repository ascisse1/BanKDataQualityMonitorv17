# Script de démarrage du backend avec Informix activé
# ========================================================

Write-Host "🚀 Démarrage du Backend Java avec Informix CBS" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""

# Configuration MySQL
$env:DB_HOST = "localhost"
$env:DB_PORT = "3306"
$env:DB_NAME = "bdqm"
$env:DB_USER = "bdqm"
$env:DB_PASSWORD = "bdqm"

# Configuration Informix CBS (IMPORTANT!)
$env:INFORMIX_HOST = "10.3.0.66"
$env:INFORMIX_PORT = "1526"
$env:INFORMIX_SERVER = "ol_bdmsa"
$env:INFORMIX_DATABASE = "bdmsa"
$env:INFORMIX_USER = "bank"
$env:INFORMIX_PASSWORD = "bank"

# ⚠️ ACTIVER INFORMIX ⚠️
$env:FEATURE_INFORMIX = "true"
$env:FEATURE_WORKFLOW = "true"
$env:FEATURE_RPA = "true"
$env:FEATURE_KPI = "true"
$env:FEATURE_LDAP = "false"

# Configuration Keycloak
$env:KEYCLOAK_REALM = "bsic-bank"
$env:KEYCLOAK_AUTH_SERVER_URL = "http://localhost:9083"
$env:KEYCLOAK_ISSUER_URI = "http://localhost:9083/realms/bsic-bank"
$env:KEYCLOAK_CLIENT_ID = "bdqm-backend"
$env:KEYCLOAK_ADMIN_CLIENT_ID = "bdqm-backend"
$env:KEYCLOAK_ADMIN_CLIENT_SECRET = "mM84Od4Uy10A0HImckJq4ARj29SLOPvp"

# JWT
$env:JWT_SECRET = "bsic-data-quality-secret-key-change-in-production-minimum-256-bits"

# CORS
$env:CORS_ORIGINS = "http://localhost:5173,http://localhost:5174,http://localhost:3000,http://localhost:9083"

# Redis
$env:REDIS_HOST = "localhost"
$env:REDIS_PORT = "6379"
$env:REDIS_PASSWORD = ""

Write-Host "✅ Variables d'environnement configurées:" -ForegroundColor Cyan
Write-Host "   - MySQL: $env:DB_HOST:$env:DB_PORT/$env:DB_NAME" -ForegroundColor White
Write-Host "   - Informix CBS: $env:INFORMIX_HOST:$env:INFORMIX_PORT/$env:INFORMIX_DATABASE" -ForegroundColor Yellow
Write-Host "   - FEATURE_INFORMIX: $env:FEATURE_INFORMIX" -ForegroundColor Green
Write-Host ""

Write-Host "🔄 Démarrage de Spring Boot..." -ForegroundColor Cyan
Write-Host ""

# Lancer Maven avec les variables d'environnement
mvn spring-boot:run
