# =====================================================
# BSIC Docker - Aide Rapide
# =====================================================

$Blue = "Blue"
$Green = "Green"
$Yellow = "Yellow"
$Cyan = "Cyan"

Write-Host ""
Write-Host "============================================================" -ForegroundColor $Blue
Write-Host "  BSIC Data Quality Platform - Aide Rapide" -ForegroundColor $Blue
Write-Host "============================================================" -ForegroundColor $Blue
Write-Host ""

Write-Host "DEMARRAGE RAPIDE" -ForegroundColor $Green
Write-Host "----------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  1. Corriger les problemes Docker :" -ForegroundColor $Yellow
Write-Host "     .\fix-all-docker-issues.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  2. Demarrer les services :" -ForegroundColor $Yellow
Write-Host "     .\docker-start.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  3. Verifier l'etat :" -ForegroundColor $Yellow
Write-Host "     & 'C:\Program Files\Docker\Docker\resources\bin\docker.exe' compose ps" -ForegroundColor $Cyan
Write-Host ""

Write-Host "COMMANDES UTILES" -ForegroundColor $Green
Write-Host "----------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  Diagnostic complet :" -ForegroundColor $Yellow
Write-Host "    .\docker-diagnose.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Voir les logs :" -ForegroundColor $Yellow
Write-Host "    .\docker-logs.ps1           # Tous les services" -ForegroundColor $Cyan
Write-Host "    .\docker-logs.ps1 mysql     # Service spécifique" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Arrêter les services :" -ForegroundColor $Yellow
Write-Host "    .\docker-stop.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Reconstruire les services :" -ForegroundColor $Yellow
Write-Host "    .\docker-rebuild.ps1" -ForegroundColor $Cyan
Write-Host ""

Write-Host "RESOLUTION DE PROBLEMES" -ForegroundColor $Green
Write-Host "-----------------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  MySQL ne demarre pas :" -ForegroundColor $Yellow
Write-Host "    .\diagnose-mysql.ps1        # Diagnostiquer" -ForegroundColor $Cyan
Write-Host "    .\fix-mysql-volume.ps1      # Reparer" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Port 3306 occupe :" -ForegroundColor $Yellow
Write-Host "    .\kill-mysql-as-admin.ps1" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Corriger les credentials Docker :" -ForegroundColor $Yellow
Write-Host "    .\fix-docker-credentials.ps1" -ForegroundColor $Cyan
Write-Host ""

Write-Host "ACCES AUX SERVICES" -ForegroundColor $Green
Write-Host "------------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  Frontend:    http://localhost" -ForegroundColor $Cyan
Write-Host "  Backend API: http://localhost:8080" -ForegroundColor $Cyan
Write-Host "  Keycloak:    http://localhost:8180" -ForegroundColor $Cyan
Write-Host "  Grafana:     http://localhost:3000" -ForegroundColor $Cyan
Write-Host "  Prometheus:  http://localhost:9090" -ForegroundColor $Cyan
Write-Host ""

Write-Host "IDENTIFIANTS PAR DEFAUT" -ForegroundColor $Green
Write-Host "-----------------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  Application:" -ForegroundColor $Yellow
Write-Host "    Admin:       admin / admin123" -ForegroundColor $Cyan
Write-Host "    Auditor:     auditor / auditor123" -ForegroundColor $Cyan
Write-Host "    Agency User: agency001 / agency123" -ForegroundColor $Cyan
Write-Host ""
Write-Host "  Services:" -ForegroundColor $Yellow
Write-Host "    Keycloak:    admin / admin" -ForegroundColor $Cyan
Write-Host "    Grafana:     admin / admin" -ForegroundColor $Cyan
Write-Host ""

Write-Host "DOCUMENTATION" -ForegroundColor $Green
Write-Host "-------------" -ForegroundColor $Green
Write-Host ""
Write-Host "  README_DOCKER_QUICK.md   - Guide express" -ForegroundColor $Cyan
Write-Host "  START_HERE.md            - Guide de demarrage complet" -ForegroundColor $Cyan
Write-Host "  QUICK_FIX.md             - Solutions rapides" -ForegroundColor $Cyan
Write-Host "  DOCKER_FIX_GUIDE.md      - Guide de resolution detaille" -ForegroundColor $Cyan
Write-Host ""

Write-Host "============================================================" -ForegroundColor $Blue
Write-Host ""
