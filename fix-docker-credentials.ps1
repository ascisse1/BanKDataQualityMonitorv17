# =====================================================
# Fix Docker Credentials Issue
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Red = "Red"
$White = "White"

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host "  Fix Docker Credentials" -ForegroundColor $Blue
Write-Host "==========================================" -ForegroundColor $Blue
Write-Host ""

# Docker config path
$dockerConfigPath = "$env:USERPROFILE\.docker"
$dockerConfigFile = "$dockerConfigPath\config.json"

Write-Host "Checking Docker configuration..." -ForegroundColor $Yellow
Write-Host "Config path: $dockerConfigFile" -ForegroundColor $Yellow
Write-Host ""

# Create .docker directory if it doesn't exist
if (-not (Test-Path $dockerConfigPath)) {
    Write-Host "Creating .docker directory..." -ForegroundColor $Yellow
    New-Item -ItemType Directory -Path $dockerConfigPath -Force | Out-Null
}

# Backup existing config if it exists
if (Test-Path $dockerConfigFile) {
    Write-Host "Backing up existing config..." -ForegroundColor $Yellow
    $backupFile = "$dockerConfigFile.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $dockerConfigFile $backupFile
    Write-Host "Backup created: $backupFile" -ForegroundColor $Green
}

# Create or update config.json to disable credential helper
$config = @{
    "auths" = @{}
    "credsStore" = ""
}

Write-Host ""
Write-Host "Updating Docker configuration..." -ForegroundColor $Yellow
$config | ConvertTo-Json -Depth 10 | Out-File -FilePath $dockerConfigFile -Encoding ASCII -NoNewline
# Add newline at end
"`n" | Out-File -FilePath $dockerConfigFile -Encoding ASCII -Append -NoNewline

Write-Host ""
Write-Host "==========================================" -ForegroundColor $Green
Write-Host "  Configuration Updated!" -ForegroundColor $Green
Write-Host "==========================================" -ForegroundColor $Green
Write-Host ""
Write-Host "Docker credential helper has been disabled." -ForegroundColor $Green
Write-Host "This should resolve the 'docker-credential-desktop' error." -ForegroundColor $Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor $Yellow
Write-Host "  1. Try starting services again:" -ForegroundColor $White
Write-Host "     .\docker-start.ps1" -ForegroundColor $White
Write-Host ""
Write-Host "  2. If you still have issues, try:" -ForegroundColor $White
Write-Host "     - Restart Docker Desktop" -ForegroundColor $White
Write-Host "     - Log out and log back into Docker Desktop" -ForegroundColor $White
Write-Host ""
