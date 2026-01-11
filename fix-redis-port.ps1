Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Solution Redis - Port Alternative" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Le port Redis 6379 semble definitivement bloque." -ForegroundColor Yellow
Write-Host "Je vais configurer Redis pour utiliser le port 6380 a la place." -ForegroundColor Yellow
Write-Host ""

# Lire le docker-compose.full.yml
$dockerComposePath = "docker-compose.full.yml"
$content = Get-Content $dockerComposePath -Raw

# Remplacer le port Redis 6379 par 6380
$newContent = $content -replace '- "6379:6379"', '- "6380:6379"'

# Sauvegarder
Set-Content -Path $dockerComposePath -Value $newContent -NoNewline

Write-Host "[OK] Configuration modifiee:" -ForegroundColor Green
Write-Host "  Redis utilisera maintenant le port 6380 au lieu de 6379" -ForegroundColor White
Write-Host ""

# Mettre a jour le .env aussi
$envPath = ".env"
if (Test-Path $envPath) {
    $envContent = Get-Content $envPath -Raw
    $newEnvContent = $envContent -replace 'REDIS_PORT=6379', 'REDIS_PORT=6380'
    Set-Content -Path $envPath -Value $newEnvContent -NoNewline
    Write-Host "[OK] Fichier .env mis a jour (REDIS_PORT=6380)" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration terminee!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Redis utilisera maintenant le port 6380." -ForegroundColor Cyan
Write-Host ""
Write-Host "Vous pouvez maintenant demarrer:" -ForegroundColor Yellow
Write-Host "  .\start-everything.ps1" -ForegroundColor White
Write-Host ""
Write-Host "Ou demarrer Docker uniquement:" -ForegroundColor Yellow
Write-Host "  .\docker-setup.ps1" -ForegroundColor White
Write-Host ""
