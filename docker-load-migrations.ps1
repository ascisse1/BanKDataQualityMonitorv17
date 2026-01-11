# Script pour charger les migrations SQL dans MySQL Docker

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Chargement des Migrations SQL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verifier si MySQL Docker est demarre
Write-Host "[1/2] Verification de MySQL Docker..." -ForegroundColor Yellow
$mysqlCheck = docker ps --filter "name=bsic-mysql" --format "{{.Names}}" 2>&1

if ($mysqlCheck -eq "bsic-mysql") {
    Write-Host "[OK] MySQL Docker est demarre" -ForegroundColor Green
} else {
    Write-Host "[ERREUR] MySQL Docker n'est pas demarre" -ForegroundColor Red
    Write-Host "Executez d'abord: .\docker-setup.ps1" -ForegroundColor Yellow
    exit 1
}

# Charger les migrations
Write-Host ""
Write-Host "[2/2] Application des migrations SQL..." -ForegroundColor Yellow

$migrations = @(
    "backend-java\src\main\resources\db\migration\V1__initial_schema.sql",
    "backend-java\src\main\resources\db\migration\V2__ticket_system.sql",
    "backend-java\src\main\resources\db\migration\V3__rpa_jobs.sql",
    "backend-java\src\main\resources\db\migration\V4__kpis.sql",
    "backend-java\src\main\resources\db\migration\V5__data_quality_tables.sql"
)

$migrationCount = 0
foreach ($migration in $migrations) {
    if (Test-Path $migration) {
        $migrationName = Split-Path $migration -Leaf
        Write-Host "  Applying: $migrationName" -ForegroundColor Gray

        Get-Content $migration | docker exec -i bsic-mysql mysql -u bdqm -pbdqm bdqm 2>&1 | Out-Null

        if ($LASTEXITCODE -eq 0) {
            $migrationCount++
            Write-Host "    [OK]" -ForegroundColor Green
        } else {
            Write-Host "    [ATTENTION] Erreur (peut etre normal si deja appliquee)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  [ATTENTION] Fichier introuvable: $migration" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "[OK] $migrationCount migrations traitees" -ForegroundColor Green

# Charger les donnees de demonstration
Write-Host ""
Write-Host "Chargement des donnees de demonstration..." -ForegroundColor Yellow

if (Test-Path "database\load-demo-data.sql") {
    Get-Content "database\load-demo-data.sql" | docker exec -i bsic-mysql mysql -u bdqm -pbdqm bdqm 2>&1 | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Donnees de demo chargees" -ForegroundColor Green
    } else {
        Write-Host "[ATTENTION] Erreur lors du chargement (peut etre normal si deja chargees)" -ForegroundColor Yellow
    }
} else {
    Write-Host "[ATTENTION] Fichier de donnees de demo introuvable" -ForegroundColor Yellow
}

# Verifier les resultats
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Verification" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$tableCount = docker exec bsic-mysql mysql -u bdqm -pbdqm -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='bdqm';" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Tables dans la base: $tableCount" -ForegroundColor Green
} else {
    Write-Host "[ATTENTION] Impossible de verifier les tables" -ForegroundColor Yellow
}

# Compter les anomalies
$anomalyCount = docker exec bsic-mysql mysql -u bdqm -pbdqm bdqm -N -e "SELECT COUNT(*) FROM anomalies;" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Anomalies dans la base: $anomalyCount" -ForegroundColor Green
} else {
    Write-Host "[ATTENTION] Table anomalies non trouvee (normal si pas de migrations)" -ForegroundColor Yellow
}

# Resume
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Migration Terminee!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Utilisateurs de demonstration:" -ForegroundColor Cyan
Write-Host "  - admin@bsic.ci / admin123 (Admin)" -ForegroundColor White
Write-Host "  - auditor@bsic.ci / auditor123 (Auditor)" -ForegroundColor White
Write-Host "  - agency@bsic.ci / agency123 (Agency)" -ForegroundColor White
Write-Host ""
Write-Host "Prochaines etapes:" -ForegroundColor Yellow
Write-Host "  1. Demarrez le backend: cd backend-java" -ForegroundColor Gray
Write-Host "     puis: mvn spring-boot:run" -ForegroundColor Gray
Write-Host "  2. Demarrez le frontend: npm run dev" -ForegroundColor Gray
Write-Host "  3. Accedez a: http://localhost:5174" -ForegroundColor Gray
Write-Host ""
