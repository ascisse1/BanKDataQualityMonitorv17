# Script pour supprimer les fichiers model dupliqués
# Les fichiers doivent UNIQUEMENT exister dans model/mysql/ ou model/informix/

Write-Host "Nettoyage des fichiers model dupliqués..." -ForegroundColor Yellow

$modelPath = "src\main\java\com\bsic\dataqualitybackend\model"

# Fichiers qui ne devraient PAS exister directement dans model/
$duplicateFiles = @(
    "Ticket.java",
    "User.java",
    "TicketComment.java",
    "TicketIncident.java",
    "Agency.java",
    "Anomaly.java",
    "Kpi.java"
)

$filesDeleted = 0

foreach ($file in $duplicateFiles) {
    $filePath = Join-Path $modelPath $file

    if (Test-Path $filePath) {
        Write-Host "Suppression: $filePath" -ForegroundColor Red
        Remove-Item $filePath -Force
        $filesDeleted++
    }
}

if ($filesDeleted -gt 0) {
    Write-Host ""
    Write-Host "✓ $filesDeleted fichiers dupliqués supprimés" -ForegroundColor Green
    Write-Host "Recompilez maintenant: mvn clean compile -U -DskipTests" -ForegroundColor Cyan
} else {
    Write-Host "✓ Aucun fichier dupliqué trouvé" -ForegroundColor Green
}
