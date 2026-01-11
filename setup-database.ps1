# setup-database.ps1
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test de Connexion aux Bases de Donnees" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# charger .env
if (Test-Path '.env') {
  Get-Content '.env' | ForEach-Object {
    if ($_ -match '^([^#][^=]+)=(.*)$') {
      [Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim(), 'Process')
    }
  }
}

$DB_HOST = $env:DB_HOST
$DB_PORT = $env:DB_PORT
$DB_USER = $env:DB_USER
$DB_PASSWORD = $env:DB_PASSWORD
$DB_NAME = $env:DB_NAME

# Test MySQL
Write-Host "[1/2] Test MySQL..." -ForegroundColor Yellow
try {
  $args = @('-u', $DB_USER, '-p' + $DB_PASSWORD, '-h', $DB_HOST, '-P', $DB_PORT, '-N', '-e', 'SELECT VERSION();')
  $out = & mysql $args 2>&1
  if ($LASTEXITCODE -eq 0) {
    Write-Host "âœ“ MySQL OK" -ForegroundColor Green
    Write-Host "  Version: $out" -ForegroundColor Gray
  } else {
    Write-Host "âœ— MySQL echoue" -ForegroundColor Red
    Write-Host "  Erreur: $out" -ForegroundColor Red
  }
} catch {
  Write-Host "âœ— Exception: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "[2/2] Informix non teste (FEATURE_INFORMIX=false)" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan
