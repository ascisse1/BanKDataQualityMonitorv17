# Script de Correction Automatique des Problèmes de Compilation Lombok
# Usage: .\fix-compilation.ps1

Write-Host "================================" -ForegroundColor Cyan
Write-Host "Fix Backend Compilation Issues" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier qu'on est dans le bon répertoire
if (!(Test-Path "pom.xml")) {
    Write-Host "ERREUR: Ce script doit être exécuté depuis le répertoire backend-java" -ForegroundColor Red
    Write-Host "Usage: cd backend-java; .\fix-compilation.ps1" -ForegroundColor Yellow
    exit 1
}

# Étape 1: Nettoyer les caches locaux
Write-Host "Étape 1/5: Nettoyage des caches locaux..." -ForegroundColor Yellow
Remove-Item -Recurse -Force target -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force .m2 -ErrorAction SilentlyContinue
Write-Host "✓ Caches locaux nettoyés" -ForegroundColor Green

# Étape 2: Nettoyer le cache Maven du projet
Write-Host ""
Write-Host "Étape 2/5: Nettoyage du cache Maven pour ce projet..." -ForegroundColor Yellow
$m2Path = Join-Path $env:USERPROFILE ".m2\repository\com\bsic"
if (Test-Path $m2Path) {
    Remove-Item -Recurse -Force $m2Path -ErrorAction SilentlyContinue
    Write-Host "✓ Cache Maven projet nettoyé" -ForegroundColor Green
} else {
    Write-Host "✓ Pas de cache Maven projet à nettoyer" -ForegroundColor Green
}

# Étape 3: Vérifier Java
Write-Host ""
Write-Host "Étape 3/5: Vérification de Java..." -ForegroundColor Yellow
$javaVersion = java -version 2>&1 | Select-String "version"
Write-Host "Java installé: $javaVersion" -ForegroundColor Cyan

if ($javaVersion -notmatch "17\.") {
    Write-Host "⚠ ATTENTION: Java 17 est recommandé" -ForegroundColor Yellow
}

# Étape 4: Vérifier Maven
Write-Host ""
Write-Host "Étape 4/5: Vérification de Maven..." -ForegroundColor Yellow
try {
    $mavenVersion = mvn -version 2>&1 | Select-Object -First 1
    Write-Host "Maven installé: $mavenVersion" -ForegroundColor Cyan
} catch {
    Write-Host "✗ ERREUR: Maven n'est pas installé ou pas dans le PATH" -ForegroundColor Red
    exit 1
}

# Étape 5: Compiler
Write-Host ""
Write-Host "Étape 5/5: Compilation du projet..." -ForegroundColor Yellow
Write-Host "Ceci peut prendre quelques minutes..." -ForegroundColor Cyan
Write-Host ""

$compileResult = mvn clean compile -U -DskipTests 2>&1

# Afficher les 20 dernières lignes de la sortie
$compileResult | Select-Object -Last 20 | ForEach-Object { Write-Host $_ }

# Vérifier le résultat
if ($compileResult -match "BUILD SUCCESS") {
    Write-Host ""
    Write-Host "================================" -ForegroundColor Green
    Write-Host "✓ COMPILATION RÉUSSIE!" -ForegroundColor Green
    Write-Host "================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Vous pouvez maintenant démarrer le serveur avec:" -ForegroundColor Cyan
    Write-Host "  mvn spring-boot:run" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "================================" -ForegroundColor Red
    Write-Host "✗ La compilation a échoué" -ForegroundColor Red
    Write-Host "================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Options de dépannage:" -ForegroundColor Yellow
    Write-Host "1. Vérifier le fichier FIX_LOMBOK_ISSUE.md pour plus de détails" -ForegroundColor White
    Write-Host "2. Exécuter avec logs détaillés: mvn clean compile -X > compile-log.txt" -ForegroundColor White
    Write-Host "3. Nettoyer complètement Maven: Remove-Item -Recurse -Force `$env:USERPROFILE\.m2\repository" -ForegroundColor White
    Write-Host ""

    # Sauvegarder le log complet
    $compileResult | Out-File -FilePath "compilation-error.log"
    Write-Host "Log complet sauvegardé dans: compilation-error.log" -ForegroundColor Cyan
}
