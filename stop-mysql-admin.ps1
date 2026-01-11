# Script pour arrêter MySQL80 en mode Administrateur
# Ce script se relance automatiquement en admin si nécessaire

# Vérifier si on est administrateur
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host "  Elevation Administrateur Necessaire" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Ce script doit s'executer en tant qu'administrateur." -ForegroundColor White
    Write-Host "Relancement automatique en cours..." -ForegroundColor Gray
    Write-Host ""
    
    # Relancer le script en admin
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# On est maintenant admin, continuer
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Arret du Service MySQL Local" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Mode Administrateur: " -NoNewline
Write-Host "ACTIF" -ForegroundColor Green
Write-Host ""

# Vérifier si MySQL80 existe
$mysqlService = Get-Service -Name MySQL80 -ErrorAction SilentlyContinue

if (-not $mysqlService) {
    Write-Host "Service MySQL80 introuvable." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Services MySQL detectes:" -ForegroundColor Gray
    Get-Service | Where-Object { $_.Name -like '*mysql*' } | Format-Table Name, Status, DisplayName
    Write-Host ""
    Write-Host "Si aucun service MySQL n'est liste, le port 3306 est peut-etre" -ForegroundColor Gray
    Write-Host "utilise par une autre application." -ForegroundColor Gray
    Write-Host ""
    Pause
    exit
}

Write-Host "Service trouve: $($mysqlService.DisplayName)" -ForegroundColor White
Write-Host "Statut actuel: " -NoNewline
if ($mysqlService.Status -eq 'Running') {
    Write-Host "En cours d'execution" -ForegroundColor Yellow
} else {
    Write-Host "$($mysqlService.Status)" -ForegroundColor Gray
}
Write-Host ""

if ($mysqlService.Status -eq 'Running') {
    Write-Host "Arret du service en cours..." -ForegroundColor Yellow
    try {
        Stop-Service -Name MySQL80 -Force -ErrorAction Stop
        Write-Host "Service arrete avec succes!" -ForegroundColor Green
    } catch {
        Write-Host "ERREUR lors de l'arret du service:" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        Write-Host ""
        Pause
        exit 1
    }
} else {
    Write-Host "Le service est deja arrete." -ForegroundColor Green
}

Write-Host ""

# Vérifier le statut final
$finalStatus = Get-Service -Name MySQL80
Write-Host "Statut final: " -NoNewline
if ($finalStatus.Status -eq 'Stopped') {
    Write-Host "ARRETE" -ForegroundColor Green
} else {
    Write-Host "$($finalStatus.Status)" -ForegroundColor Yellow
}

Write-Host ""

# Vérifier le port 3306
Write-Host "Verification du port 3306..." -ForegroundColor Gray
$port3306 = Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue
if ($port3306) {
    Write-Host "ATTENTION: Le port 3306 est toujours utilise!" -ForegroundColor Yellow
    Write-Host "Processus utilisant le port:" -ForegroundColor Gray
    $port3306 | Select-Object LocalAddress, LocalPort, State, OwningProcess | Format-Table
} else {
    Write-Host "Port 3306: " -NoNewline
    Write-Host "LIBRE" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TERMINE" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Vous pouvez maintenant demarrer Docker MySQL." -ForegroundColor White
Write-Host ""
Write-Host "Commandes suivantes:" -ForegroundColor Yellow
Write-Host "  cd backend-java" -ForegroundColor White
Write-Host "  docker-compose -f src/main/docker/services.yml up -d" -ForegroundColor White
Write-Host ""
Write-Host "Ou utilisez le script de demarrage complet:" -ForegroundColor Yellow
Write-Host "  .\start-application.ps1" -ForegroundColor White
Write-Host ""

Pause
