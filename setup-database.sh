# Script de configuration automatique des bases de données
# Pour Windows PowerShell

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration des Bases de Données" -ForegroundColor Cyan
Write-Host "BSIC Bank Data Quality Monitor" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier si MySQL est installé
Write-Host "[1/6] Vérification de MySQL..." -ForegroundColor Yellow
try {
    $mysqlVersion = mysql --version 2>$null
    Write-Host "✓ MySQL trouvé: $mysqlVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ MySQL n'est pas installé ou pas dans le PATH" -ForegroundColor Red
    Write-Host "Téléchargez MySQL depuis: https://dev.mysql.com/downloads/mysql/" -ForegroundColor Yellow
    exit 1
}

# Charger les variables d'environnement depuis .env
Write-Host ""
Write-Host "[2/6] Chargement de la configuration..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Get-Content ".env" | ForEach-Object {
        if ($_ -match "^([^#][^=]+)=(.*)$") {
            $name = $matches[1].Trim()
            $value = $matches[2].Trim()
            [Environment]::SetEnvironmentVariable($name, $value, "Process")
        }
    }
    Write-Host "✓ Configuration chargée depuis .env" -ForegroundColor Green
} else {
    Write-Host "✗ Fichier .env introuvable" -ForegroundColor Red
    Write-Host "Copiez .env.example vers .env et configurez-le" -ForegroundColor Yellow
    exit 1
}

$DB_HOST = $env:DB_HOST
$DB_PORT = $env:DB_PORT
$DB_USER = $env:DB_USER
$DB_PASSWORD = $env:DB_PASSWORD
$DB_NAME = $env:DB_NAME

Write-Host "Configuration MySQL:" -ForegroundColor Cyan
Write-Host "  Host: ${DB_HOST}"
Write-Host "  Port: ${DB_PORT}"
Write-Host "  Database: ${DB_NAME}"
Write-Host "  User: ${DB_USER}"

# Demander le mot de passe root MySQL
Write-Host ""
Write-Host "[3/6] Connexion à MySQL..." -ForegroundColor Yellow
$rootPassword = Read-Host "Entrez le mot de passe root MySQL" -AsSecureString
$rootPasswordPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($rootPassword))

# Créer la base de données et l'utilisateur
Write-Host ""
Write-Host "[4/6] Création de la base de données '$DB_NAME'..." -ForegroundColor Yellow

$createDbScript = @"
CREATE DATABASE IF NOT EXISTS $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'%';
FLUSH PRIVILEGES;
"@

$createDbScript | & mysql -u root "-p$rootPasswordPlain" 2>&1 | Out-Null

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Base de données créée avec succès" -ForegroundColor Green
} else {
    Write-Host "✗ Erreur lors de la création de la base de données" -ForegroundColor Red
    Write-Host "Vérifiez le mot de passe root MySQL" -ForegroundColor Yellow
    exit 1
}

# Appliquer les migrations
Write-Host ""
Write-Host "[5/6] Application des migrations SQL..." -ForegroundColor Yellow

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
        Write-Host "  Applying: $migration" -ForegroundColor Gray
        Get-Content $migration | & mysql -u $DB_USER "-p$DB_PASSWORD" $DB_NAME 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            $migrationCount++
            Write-Host "    ✓" -ForegroundColor Green
        } else {
            Write-Host "    ✗ Erreur" -ForegroundColor Red
        }
    }
}

Write-Host "✓ $migrationCount migrations appliquées" -ForegroundColor Green

# Charger les données de démo
Write-Host ""
Write-Host "[6/6] Chargement des données de démonstration..." -ForegroundColor Yellow

if (Test-Path "database\load-demo-data.sql") {
    Get-Content "database\load-demo-data.sql" | & mysql -u $DB_USER "-p$DB_PASSWORD" $DB_NAME 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Données de démo chargées" -ForegroundColor Green
    } else {
        Write-Host "⚠ Erreur lors du chargement des données (peut être normal si déjà chargées)" -ForegroundColor Yellow
    }
} else {
    Write-Host "⚠ Fichier de données de démo introuvable" -ForegroundColor Yellow
}

# Vérifier la configuration
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Vérification de la configuration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$checkArgs = @("-u", $DB_USER, "-p$DB_PASSWORD", "-N", "-e", "SELECT COUNT(*) as count FROM information_schema.tables WHERE table_schema = '$DB_NAME';")
$tableCount = & mysql $checkArgs 2>$null

if ($tableCount) {
    Write-Host "✓ $tableCount tables créées dans la base '$DB_NAME'" -ForegroundColor Green
} else {
    Write-Host "⚠ Impossible de vérifier les tables" -ForegroundColor Yellow
}

# Résumé
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Configuration terminée!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Base de données MySQL configurée:" -ForegroundColor Cyan
Write-Host "  - Host: ${DB_HOST}:${DB_PORT}"
Write-Host "  - Database: ${DB_NAME}"
Write-Host "  - User: ${DB_USER}"
Write-Host ""
Write-Host "Utilisateurs de démonstration:" -ForegroundColor Cyan
Write-Host "  - admin@bsic.ci / admin123 (Admin)"
Write-Host "  - auditor@bsic.ci / auditor123 (Auditor)"
Write-Host "  - agency@bsic.ci / agency123 (Agency)"
Write-Host ""
Write-Host "Prochaines étapes:" -ForegroundColor Yellow
Write-Host "  1. Démarrez le backend: cd backend-java && mvn spring-boot:run"
Write-Host "  2. Démarrez le frontend: npm run dev"
Write-Host "  3. Accédez à http://localhost:5174"
Write-Host ""
Write-Host "Pour configurer Informix CBS, consultez GUIDE_CONFIGURATION_BDD.md" -ForegroundColor Cyan
Write-Host ""
