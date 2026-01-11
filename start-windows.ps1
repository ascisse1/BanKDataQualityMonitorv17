# Script de démarrage pour Windows Server 2016
# BSIC Bank Data Quality Monitor

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  BSIC Bank Data Quality Monitor" -ForegroundColor Cyan
Write-Host "  Démarrage de l'application" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier que nous sommes dans le bon répertoire
if (-not (Test-Path "package.json")) {
    Write-Host "Erreur: Veuillez exécuter ce script depuis la racine du projet" -ForegroundColor Red
    exit 1
}

# Vérifier Node.js
Write-Host "[1/6] Vérification de Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "  ✓ Node.js installé: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Node.js n'est pas installé" -ForegroundColor Red
    Write-Host "  Téléchargez depuis: https://nodejs.org" -ForegroundColor Yellow
    exit 1
}

# Vérifier Java
Write-Host "[2/6] Vérification de Java..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-String "version"
    Write-Host "  ✓ Java installé: $javaVersion" -ForegroundColor Green
} catch {
    Write-Host "  ✗ Java n'est pas installé" -ForegroundColor Red
    Write-Host "  Téléchargez depuis: https://adoptium.net/" -ForegroundColor Yellow
    exit 1
}

# Vérifier MySQL
Write-Host "[3/6] Vérification de MySQL..." -ForegroundColor Yellow
$mysqlService = Get-Service -Name "MySQL*" -ErrorAction SilentlyContinue
if ($mysqlService) {
    if ($mysqlService.Status -eq "Running") {
        Write-Host "  ✓ MySQL est en cours d'exécution" -ForegroundColor Green
    } else {
        Write-Host "  ! MySQL est installé mais arrêté. Démarrage..." -ForegroundColor Yellow
        Start-Service $mysqlService.Name
        Write-Host "  ✓ MySQL démarré" -ForegroundColor Green
    }
} else {
    Write-Host "  ✗ MySQL n'est pas installé" -ForegroundColor Red
    Write-Host "  Téléchargez depuis: https://dev.mysql.com/downloads/mysql/" -ForegroundColor Yellow
    exit 1
}

# Vérifier le fichier .env
Write-Host "[4/6] Vérification de la configuration..." -ForegroundColor Yellow
if (-not (Test-Path ".env")) {
    Write-Host "  ! Fichier .env manquant. Copie depuis .env.example..." -ForegroundColor Yellow
    Copy-Item ".env.example" ".env"
    Write-Host "  ✓ Fichier .env créé. Veuillez le configurer." -ForegroundColor Green
    notepad .env
    Write-Host "  Appuyez sur Entrée après avoir configuré le fichier .env..." -ForegroundColor Yellow
    Read-Host
}

# Installer les dépendances si nécessaire
Write-Host "[5/6] Vérification des dépendances..." -ForegroundColor Yellow
if (-not (Test-Path "node_modules")) {
    Write-Host "  Installation des dépendances Node.js..." -ForegroundColor Yellow
    npm install
    Write-Host "  ✓ Dépendances installées" -ForegroundColor Green
}

# Compiler le backend Java si nécessaire
if (-not (Test-Path "backend-java\target\data-quality-backend-0.0.1-SNAPSHOT.jar")) {
    Write-Host "  Compilation du backend Java..." -ForegroundColor Yellow
    Push-Location backend-java
    mvn clean install -DskipTests
    Pop-Location
    Write-Host "  ✓ Backend compilé" -ForegroundColor Green
} else {
    Write-Host "  ✓ Backend déjà compilé" -ForegroundColor Green
}

Write-Host ""
Write-Host "[6/6] Démarrage des services..." -ForegroundColor Yellow
Write-Host ""

# Fonction pour démarrer un processus
function Start-ServiceProcess {
    param (
        [string]$Name,
        [string]$Command,
        [string]$Arguments,
        [string]$WorkingDirectory
    )

    Write-Host "  Démarrage de $Name..." -ForegroundColor Cyan

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $Command
    $psi.Arguments = $Arguments
    $psi.WorkingDirectory = $WorkingDirectory
    $psi.UseShellExecute = $true
    $psi.CreateNoWindow = $false

    $process = [System.Diagnostics.Process]::Start($psi)

    Write-Host "  ✓ $Name démarré (PID: $($process.Id))" -ForegroundColor Green

    return $process
}

# Démarrer le backend Java
$backendPath = Join-Path $PSScriptRoot "backend-java"
$jarPath = Join-Path $backendPath "target\data-quality-backend-0.0.1-SNAPSHOT.jar"

if (Test-Path $jarPath) {
    $backendProcess = Start-ServiceProcess -Name "Backend Java (Spring Boot)" `
        -Command "java" `
        -Arguments "-jar `"$jarPath`"" `
        -WorkingDirectory $backendPath

    Start-Sleep -Seconds 5
} else {
    Write-Host "  ✗ JAR du backend introuvable. Veuillez compiler avec 'mvn clean install'" -ForegroundColor Red
    exit 1
}

# Démarrer le frontend
$frontendProcess = Start-ServiceProcess -Name "Frontend (Vite)" `
    -Command "npm" `
    -Arguments "run dev" `
    -WorkingDirectory $PSScriptRoot

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Application démarrée avec succès!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "URLs d'accès:" -ForegroundColor White
Write-Host "  Frontend:  http://localhost:5174" -ForegroundColor Cyan
Write-Host "  Backend:   http://localhost:8080" -ForegroundColor Cyan
Write-Host "  Keycloak:  http://localhost:9083" -ForegroundColor Cyan
Write-Host ""
Write-Host "Utilisateurs de test:" -ForegroundColor White
Write-Host "  Admin:     admin@bsic.ci / admin123" -ForegroundColor Cyan
Write-Host "  Auditeur:  auditor@bsic.ci / auditor123" -ForegroundColor Cyan
Write-Host "  Agence:    ag001@bsic.ci / ag001pass" -ForegroundColor Cyan
Write-Host ""
Write-Host "Appuyez sur Ctrl+C pour arrêter les services" -ForegroundColor Yellow
Write-Host ""

# Attendre que l'utilisateur arrête les services
try {
    Wait-Event -Timeout ([int]::MaxValue)
} catch {
    Write-Host ""
    Write-Host "Arrêt des services..." -ForegroundColor Yellow

    if ($frontendProcess -and !$frontendProcess.HasExited) {
        Stop-Process -Id $frontendProcess.Id -Force
        Write-Host "  ✓ Frontend arrêté" -ForegroundColor Green
    }

    if ($backendProcess -and !$backendProcess.HasExited) {
        Stop-Process -Id $backendProcess.Id -Force
        Write-Host "  ✓ Backend arrêté" -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "Services arrêtés." -ForegroundColor Green
}
