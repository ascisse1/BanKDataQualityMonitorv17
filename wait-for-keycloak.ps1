#!/usr/bin/env pwsh
# Script pour attendre que Keycloak soit completement pret

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Attente du Demarrage de Keycloak" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$keycloakUrl = "http://localhost:9084/realms/bsic-bank/.well-known/openid-configuration"
$maxAttempts = 60
$attempt = 0
$waitSeconds = 5

Write-Host "URL testee: $keycloakUrl" -ForegroundColor Gray
Write-Host "Temps maximum: $($maxAttempts * $waitSeconds) secondes ($maxAttempts tentatives)" -ForegroundColor Gray
Write-Host ""
Write-Host "IMPORTANT: Keycloak prend 90-150 secondes a demarrer." -ForegroundColor Magenta
Write-Host "           Ne pas arreter ce script avant au moins 2 minutes!" -ForegroundColor Magenta
Write-Host ""

while ($attempt -lt $maxAttempts) {
    $attempt++
    $elapsed = $attempt * $waitSeconds

    # Messages d'encouragement aux jalons importants
    if ($attempt -eq 6) {
        Write-Host ""
        Write-Host "30 secondes ecoulees - Keycloak demarre la JVM..." -ForegroundColor Cyan
    }
    elseif ($attempt -eq 12) {
        Write-Host ""
        Write-Host "60 secondes ecoulees - Keycloak initialise Quarkus..." -ForegroundColor Cyan
    }
    elseif ($attempt -eq 18) {
        Write-Host ""
        Write-Host "90 secondes ecoulees - Keycloak devrait etre pret bientot..." -ForegroundColor Cyan
    }
    elseif ($attempt -eq 24) {
        Write-Host ""
        Write-Host "120 secondes ecoulees - Encore un peu de patience..." -ForegroundColor Cyan
    }

    Write-Host "[Tentative $attempt/$maxAttempts - ${elapsed}s]" -NoNewline -ForegroundColor Yellow

    try {
        # Tenter de recuperer la configuration OpenID
        $response = Invoke-WebRequest -Uri $keycloakUrl -TimeoutSec 3 -ErrorAction Stop

        # Verifier que la reponse est valide JSON
        $json = $response.Content | ConvertFrom-Json

        # Verifier que les champs essentiels sont presents
        if ($json.issuer -and $json.authorization_endpoint -and $json.token_endpoint) {
            Write-Host " [OK] Keycloak est pret!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Configuration recuperee:" -ForegroundColor Cyan
            Write-Host "  - Issuer: $($json.issuer)" -ForegroundColor Gray
            Write-Host "  - Authorization: $($json.authorization_endpoint)" -ForegroundColor Gray
            Write-Host "  - Token: $($json.token_endpoint)" -ForegroundColor Gray
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "Keycloak Pret!" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
            Write-Host ""
            Write-Host "Vous pouvez maintenant demarrer le backend:" -ForegroundColor Cyan
            Write-Host "  cd backend-java" -ForegroundColor White
            Write-Host "  mvn spring-boot:run" -ForegroundColor White
            Write-Host ""
            exit 0
        } else {
            Write-Host " Configuration incomplete, nouvel essai..." -ForegroundColor Yellow
        }
    }
    catch {
        $errorMsg = $_.Exception.Message
        if ($errorMsg -like "*Connection refused*" -or $errorMsg -like "*connexion*refusée*") {
            Write-Host " Keycloak pas encore demarre..." -ForegroundColor Yellow
        }
        elseif ($errorMsg -like "*Unexpected end of file*" -or $errorMsg -like "*connexion*fermée*" -or $errorMsg -like "*fermée*") {
            Write-Host " Keycloak demarre, attendez..." -ForegroundColor Yellow
        }
        elseif ($errorMsg -like "*timeout*") {
            Write-Host " Timeout, nouvel essai..." -ForegroundColor Yellow
        }
        elseif ($errorMsg -like "*404*" -or $errorMsg -like "*Not Found*") {
            Write-Host " Realm pas encore configure..." -ForegroundColor Yellow
        }
        else {
            Write-Host " En attente..." -ForegroundColor Yellow
        }
    }

    if ($attempt -lt $maxAttempts) {
        Start-Sleep -Seconds $waitSeconds
    }
}

# Timeout atteint
Write-Host ""
Write-Host "========================================" -ForegroundColor Red
Write-Host "TIMEOUT - Keycloak n'est pas pret" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Red
Write-Host ""
Write-Host "Keycloak prend plus de $($maxAttempts * $waitSeconds) secondes a demarrer." -ForegroundColor Yellow
Write-Host ""
Write-Host "Actions possibles:" -ForegroundColor Cyan
Write-Host "  1. Verifiez les logs Keycloak:" -ForegroundColor White
Write-Host "     docker logs bsic-keycloak" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Redemarrez Keycloak:" -ForegroundColor White
Write-Host "     docker-compose -f docker-compose.full.yml restart keycloak" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. Relancez ce script:" -ForegroundColor White
Write-Host "     .\wait-for-keycloak.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "  4. Si le probleme persiste, redemarrez tout:" -ForegroundColor White
Write-Host "     docker-compose -f docker-compose.full.yml down" -ForegroundColor Gray
Write-Host "     .\start-everything.ps1" -ForegroundColor Gray
Write-Host ""

exit 1
