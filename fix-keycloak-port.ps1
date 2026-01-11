Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Solution Keycloak - Port Alternative" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Le port Keycloak 9083 est occupe." -ForegroundColor Yellow
Write-Host "Je vais configurer Keycloak pour utiliser le port 9084 a la place." -ForegroundColor Yellow
Write-Host ""

# Lire le docker-compose.full.yml
$dockerComposePath = "docker-compose.full.yml"
$content = Get-Content $dockerComposePath -Raw

# Remplacer tous les ports Keycloak 9083 par 9084
$newContent = $content -replace '- "9083:9083"', '- "9084:9084"'
$newContent = $newContent -replace '- "9083:8080"', '- "9084:8080"'
$newContent = $newContent -replace 'KC_HTTP_PORT: 9083', 'KC_HTTP_PORT: 9084'
$newContent = $newContent -replace '--http-port=9083', '--http-port=9084'
$newContent = $newContent -replace 'http://localhost:9083', 'http://localhost:9084'

# Sauvegarder
Set-Content -Path $dockerComposePath -Value $newContent -NoNewline

Write-Host "[OK] Configuration modifiee:" -ForegroundColor Green
Write-Host "  Keycloak utilisera maintenant le port 9084 au lieu de 9083" -ForegroundColor White
Write-Host ""

# Mettre a jour le .env aussi
$envPath = ".env"
if (Test-Path $envPath) {
    $envContent = Get-Content $envPath -Raw
    $newEnvContent = $envContent -replace 'KEYCLOAK_PORT=9083', 'KEYCLOAK_PORT=9084'
    $newEnvContent = $newEnvContent -replace 'http://localhost:9083', 'http://localhost:9084'
    Set-Content -Path $envPath -Value $newEnvContent -NoNewline
    Write-Host "[OK] Fichier .env mis a jour (KEYCLOAK_PORT=9084)" -ForegroundColor Green
}

# Mettre a jour les fichiers de config backend-java si necessaire
$backendConfigPaths = @(
    "backend-java/src/main/resources/application.yml",
    "backend-java/src/main/resources/application-dev.yml"
)

foreach ($configPath in $backendConfigPaths) {
    if (Test-Path $configPath) {
        $configContent = Get-Content $configPath -Raw
        if ($configContent -match "9083") {
            $newConfigContent = $configContent -replace ':9083', ':9084'
            Set-Content -Path $configPath -Value $newConfigContent -NoNewline
            Write-Host "[OK] Mis a jour: $configPath" -ForegroundColor Green
        }
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration terminee!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Keycloak utilisera maintenant le port 9084." -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT:" -ForegroundColor Yellow
Write-Host "  L'URL Keycloak est maintenant:" -ForegroundColor White
Write-Host "  http://localhost:9084" -ForegroundColor Cyan
Write-Host ""
Write-Host "Vous pouvez maintenant demarrer:" -ForegroundColor Yellow
Write-Host "  .\start-everything.ps1" -ForegroundColor White
Write-Host ""
