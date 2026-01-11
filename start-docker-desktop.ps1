Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Demarrage de Docker Desktop" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verifier si Docker Desktop est installe
$dockerDesktopPath = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
if (-not (Test-Path $dockerDesktopPath)) {
    Write-Host "[ERREUR] Docker Desktop n'est pas trouve" -ForegroundColor Red
    Write-Host "Chemin attendu: $dockerDesktopPath" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Installez Docker Desktop depuis:" -ForegroundColor Yellow
    Write-Host "https://www.docker.com/products/docker-desktop" -ForegroundColor White
    exit 1
}

# Verifier si Docker est deja demarre
Write-Host "[1/3] Verification de l'etat de Docker..." -ForegroundColor Yellow
try {
    docker ps 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Docker est deja demarre et pret!" -ForegroundColor Green
        Write-Host ""
        Write-Host "Vous pouvez maintenant executer:" -ForegroundColor Cyan
        Write-Host "  .\start-everything.ps1" -ForegroundColor White
        exit 0
    }
} catch {}

# Docker n'est pas demarre, on le lance
Write-Host "[INFO] Docker n'est pas demarre" -ForegroundColor Yellow
Write-Host ""

Write-Host "[2/3] Lancement de Docker Desktop..." -ForegroundColor Yellow
Start-Process -FilePath $dockerDesktopPath

Write-Host "[OK] Docker Desktop lance" -ForegroundColor Green
Write-Host ""

Write-Host "[3/3] Attente du demarrage complet de Docker..." -ForegroundColor Yellow
Write-Host "Cela peut prendre 30-60 secondes..." -ForegroundColor Gray
Write-Host ""

$maxAttempts = 60
$attempt = 0
$dockerReady = $false

while (($attempt -lt $maxAttempts) -and (-not $dockerReady)) {
    $attempt++

    try {
        docker ps 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $dockerReady = $true
            break
        }
    } catch {}

    # Afficher un point toutes les 2 secondes
    if ($attempt % 2 -eq 0) {
        Write-Host "." -NoNewline -ForegroundColor Gray
    }

    Start-Sleep -Seconds 1
}

Write-Host ""
Write-Host ""

if ($dockerReady) {
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Docker Desktop est Pret!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Temps d'attente: $attempt secondes" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Vous pouvez maintenant demarrer l'application:" -ForegroundColor Yellow
    Write-Host "  .\start-everything.ps1" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "Timeout!" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Docker Desktop prend plus de temps que prevu." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Actions possibles:" -ForegroundColor Cyan
    Write-Host "1. Attendez encore 30 secondes" -ForegroundColor White
    Write-Host "2. Verifiez l'icone Docker dans la barre des taches" -ForegroundColor White
    Write-Host "3. Quand l'icone est verte, executez:" -ForegroundColor White
    Write-Host "   .\start-everything.ps1" -ForegroundColor Gray
    Write-Host ""
}
