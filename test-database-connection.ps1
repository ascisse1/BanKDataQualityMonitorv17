@"
# Script de test des connexions aux bases de données
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test de Connexion aux Bases de Données" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Charger les variables d'environnement
if (Test-Path ".env") {
    Get-Content ".env" | ForEach-Object {
        if (`$_ -match "^([^#][^=]+)=(.*)`$") {
            `$name = `$matches[1].Trim()
            `$value = `$matches[2].Trim()
            [Environment]::SetEnvironmentVariable(`$name, `$value, "Process")
        }
    }
}

`$DB_HOST = `$env:DB_HOST
`$DB_PORT = `$env:DB_PORT
`$DB_USER = `$env:DB_USER
`$DB_PASSWORD = `$env:DB_PASSWORD
`$DB_NAME = `$env:DB_NAME
`$INFORMIX_HOST = `$env:INFORMIX_HOST
`$INFORMIX_PORT = `$env:INFORMIX_PORT
`$FEATURE_INFORMIX = `$env:FEATURE_INFORMIX

# Test MySQL
Write-Host "[1/2] Test de connexion MySQL..." -ForegroundColor Yellow
Write-Host "  Host: `${DB_HOST}:`${DB_PORT}" -ForegroundColor Gray
Write-Host "  Database: `$DB_NAME" -ForegroundColor Gray
Write-Host "  User: `$DB_USER" -ForegroundColor Gray

try {
    `$mysqlArgs = @("-u", `$DB_USER, "-p`$DB_PASSWORD", "-h", `$DB_HOST, "-P", `$DB_PORT, "-N", "-e", "SELECT VERSION();")
    `$mysqlTest = & mysql `$mysqlArgs 2>&1
    if (`$LASTEXITCODE -eq 0) {
        Write-Host "✓ MySQL connecté avec succès" -ForegroundColor Green
        Write-Host "  Version: `$mysqlTest" -ForegroundColor Gray

        # Compter les tables
        `$tableArgs = @("-u", `$DB_USER, "-p`$DB_PASSWORD", "-N", "-e", "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '`$DB_NAME';")
        `$tableCount = & mysql `$tableArgs 2>&1
        Write-Host "  Tables: `$tableCount" -ForegroundColor Gray

        # Compter les anomalies
        `$anomalyArgs = @("-u", `$DB_USER, "-p`$DB_PASSWORD", `$DB_NAME, "-N", "-e", "SELECT COUNT(*) FROM anomalies;")
        `$anomalyCount = & mysql `$anomalyArgs 2>&1
        Write-Host "  Anomalies: `$anomalyCount" -ForegroundColor Gray
    } else {
        Write-Host "✗ Échec de connexion MySQL" -ForegroundColor Red
        Write-Host "  Erreur: `$mysqlTest" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Erreur MySQL: `$_" -ForegroundColor Red
}

Write-Host ""

# Test Informix
if (`$FEATURE_INFORMIX -eq "true") {
    Write-Host "[2/2] Test de connexion Informix CBS..." -ForegroundColor Yellow
    Write-Host "  Host: `${INFORMIX_HOST}:`${INFORMIX_PORT}" -ForegroundColor Gray
    Write-Host "  Database: `$env:INFORMIX_DATABASE" -ForegroundColor Gray

    # Test de connectivité réseau
    Write-Host "  Test de connectivité réseau..." -ForegroundColor Gray
    `$ping = Test-Connection -ComputerName `$INFORMIX_HOST -Count 1 -Quiet
    if (`$ping) {
        Write-Host "  ✓ Serveur Informix accessible" -ForegroundColor Green
    } else {
        Write-Host "  ✗ Serveur Informix non accessible" -ForegroundColor Red
    }

    # Test du port
    Write-Host "  Test du port `$INFORMIX_PORT..." -ForegroundColor Gray
    `$tcpClient = New-Object System.Net.Sockets.TcpClient
    try {
        `$tcpClient.Connect(`$INFORMIX_HOST, `$INFORMIX_PORT)
        Write-Host "  ✓ Port `$INFORMIX_PORT ouvert" -ForegroundColor Green
        `$tcpClient.Close()
    } catch {
        Write-Host "  ✗ Port `$INFORMIX_PORT fermé ou filtré" -ForegroundColor Red
    }

    # Test JDBC/ODBC via Node.js
    if (Test-Path "scripts\test-informix-connection.js") {
        Write-Host "  Exécution du test JDBC..." -ForegroundColor Gray
        node scripts\test-informix-connection.js 2>&1 | Out-Null
        if (`$LASTEXITCODE -eq 0) {
            Write-Host "✓ Informix CBS connecté via JDBC" -ForegroundColor Green
        } else {
            Write-Host "⚠ Connexion Informix via JDBC non testée" -ForegroundColor Yellow
            Write-Host "  Exécutez: npm run test:informix" -ForegroundColor Gray
        }
    }
} else {
    Write-Host "[2/2] Test Informix ignoré (FEATURE_INFORMIX=false)" -ForegroundColor Gray
}

# Résumé
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Résumé des tests" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

`$mysqlStatus = if (`$LASTEXITCODE -eq 0) { "✓ OK" } else { "✗ Échec" }
Write-Host "MySQL: `$mysqlStatus" -ForegroundColor `$(if (`$LASTEXITCODE -eq 0) { "Green" } else { "Red" })

if (`$FEATURE_INFORMIX -eq "true") {
    Write-Host "Informix: Voir ci-dessus" -ForegroundColor Yellow
} else {
    Write-Host "Informix: Non activé" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Pour plus de détails, consultez GUIDE_CONFIGURATION_BDD.md" -ForegroundColor Cyan
Write-Host ""
"@ | Out-File -FilePath "setup-database.ps1" -Encoding UTF8