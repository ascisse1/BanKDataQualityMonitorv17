# Script de Diagnostic et Réparation de l'Authentification Keycloak
# Author: Assistant
# Date: 2026-01-08

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Diagnostic Authentification Keycloak" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Function pour afficher les messages colorés
function Write-Status {
    param(
        [string]$Message,
        [string]$Type = "Info"
    )

    switch ($Type) {
        "Success" { Write-Host "✓ $Message" -ForegroundColor Green }
        "Error" { Write-Host "✗ $Message" -ForegroundColor Red }
        "Warning" { Write-Host "⚠ $Message" -ForegroundColor Yellow }
        "Info" { Write-Host "ℹ $Message" -ForegroundColor Cyan }
        default { Write-Host $Message }
    }
}

# Vérifier si Docker est installé
Write-Status "Vérification de Docker..." "Info"
$dockerInstalled = Get-Command docker -ErrorAction SilentlyContinue
if (-not $dockerInstalled) {
    Write-Status "Docker n'est pas installé ou n'est pas dans le PATH" "Error"
    Write-Host ""
    Write-Host "Solutions:" -ForegroundColor Yellow
    Write-Host "1. Installer Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    Write-Host "2. Ou utilisez les services sans Docker (configuration manuelle requise)" -ForegroundColor Yellow
    exit 1
}
Write-Status "Docker est installé" "Success"

# Vérifier si Docker est en cours d'exécution
Write-Status "Vérification de l'état de Docker..." "Info"
try {
    docker ps | Out-Null
    Write-Status "Docker est en cours d'exécution" "Success"
} catch {
    Write-Status "Docker n'est pas en cours d'exécution" "Error"
    Write-Host "Veuillez démarrer Docker Desktop et réessayer" -ForegroundColor Yellow
    exit 1
}

# Vérifier la configuration actuelle
Write-Host ""
Write-Host "--- Configuration Actuelle ---" -ForegroundColor Cyan

# Vérifier le fichier .env
if (Test-Path ".env") {
    Write-Status "Fichier .env trouvé" "Success"

    # Lire les variables importantes
    $envContent = Get-Content ".env" -Raw

    if ($envContent -match "KEYCLOAK_ISSUER_URI") {
        Write-Status "Variable KEYCLOAK_ISSUER_URI définie" "Success"
    } else {
        Write-Status "Variable KEYCLOAK_ISSUER_URI manquante" "Warning"
    }
} else {
    Write-Status "Fichier .env non trouvé" "Warning"
    Write-Host "Copie de .env.example vers .env..." -ForegroundColor Yellow
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env"
        Write-Status ".env créé" "Success"
    }
}

# Vérifier le fichier realm-config
$realmConfigPath = "backend-java/src/main/docker/realm-config/bsic-bank-realm.json"
if (Test-Path $realmConfigPath) {
    Write-Status "Fichier de configuration realm trouvé" "Success"

    # Vérifier le client bdqm-backend
    $realmConfig = Get-Content $realmConfigPath -Raw | ConvertFrom-Json
    $client = $realmConfig.clients | Where-Object { $_.clientId -eq "bdqm-backend" }

    if ($client) {
        Write-Status "Client 'bdqm-backend' trouvé dans la configuration" "Success"
        Write-Host "  Client ID: $($client.clientId)" -ForegroundColor Gray
        Write-Host "  Secret: $($client.secret)" -ForegroundColor Gray

        # Vérifier que le secret correspond
        $expectedSecret = "mM84Od4Uy10A0HImckJq4ARj29SLOPvp"
        if ($client.secret -eq $expectedSecret) {
            Write-Status "Client secret correct" "Success"
        } else {
            Write-Status "Client secret incorrect!" "Error"
            Write-Host "  Attendu: $expectedSecret" -ForegroundColor Red
            Write-Host "  Trouvé: $($client.secret)" -ForegroundColor Red
        }
    } else {
        Write-Status "Client 'bdqm-backend' non trouvé dans la configuration" "Error"
    }
} else {
    Write-Status "Fichier de configuration realm non trouvé" "Error"
}

# Vérifier l'état des conteneurs
Write-Host ""
Write-Host "--- État des Conteneurs Docker ---" -ForegroundColor Cyan

$keycloakContainer = docker ps -a --filter "name=keycloak" --format "{{.Names}}|{{.Status}}" 2>$null
if ($keycloakContainer) {
    $containerInfo = $keycloakContainer -split '\|'
    $containerName = $containerInfo[0]
    $containerStatus = $containerInfo[1]

    Write-Host "Conteneur Keycloak: $containerName" -ForegroundColor Gray
    Write-Host "État: $containerStatus" -ForegroundColor Gray

    if ($containerStatus -match "Up") {
        Write-Status "Keycloak est en cours d'exécution" "Success"

        # Vérifier la santé
        Write-Status "Vérification de la santé de Keycloak..." "Info"
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:9083/health" -TimeoutSec 5 -UseBasicParsing
            Write-Status "Keycloak répond correctement" "Success"
        } catch {
            Write-Status "Keycloak ne répond pas sur le port 9083" "Error"
            Write-Host "Erreur: $_" -ForegroundColor Red
        }
    } else {
        Write-Status "Keycloak n'est pas en cours d'exécution" "Warning"
    }
} else {
    Write-Status "Aucun conteneur Keycloak trouvé" "Warning"
}

# Proposer des actions de correction
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Actions Disponibles" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Redémarrer Keycloak (recommandé)" -ForegroundColor Yellow
Write-Host "2. Réinitialiser complètement Keycloak (supprime les données existantes)" -ForegroundColor Yellow
Write-Host "3. Afficher les logs Keycloak" -ForegroundColor Yellow
Write-Host "4. Vérifier la configuration du backend Spring Boot" -ForegroundColor Yellow
Write-Host "5. Ouvrir l'Admin Console Keycloak dans le navigateur" -ForegroundColor Yellow
Write-Host "6. Afficher le guide de configuration complet" -ForegroundColor Yellow
Write-Host "7. Quitter" -ForegroundColor Yellow
Write-Host ""

$choice = Read-Host "Choisissez une action (1-7)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Status "Redémarrage de Keycloak..." "Info"

        Set-Location "backend-java/src/main/docker"
        docker compose -f keycloak.yml restart keycloak

        Write-Host ""
        Write-Status "Keycloak redémarré. Attendez 30 secondes pour qu'il soit prêt..." "Success"
        Start-Sleep -Seconds 5

        Write-Host ""
        Write-Host "Vérification de la disponibilité..." -ForegroundColor Cyan
        $retries = 0
        $maxRetries = 12
        $ready = $false

        while ($retries -lt $maxRetries -and -not $ready) {
            try {
                $response = Invoke-WebRequest -Uri "http://localhost:9083/health" -TimeoutSec 5 -UseBasicParsing
                $ready = $true
                Write-Status "Keycloak est prêt!" "Success"
            } catch {
                $retries++
                Write-Host "Tentative $retries/$maxRetries..." -ForegroundColor Gray
                Start-Sleep -Seconds 5
            }
        }

        if (-not $ready) {
            Write-Status "Keycloak met trop de temps à démarrer. Consultez les logs." "Warning"
        }

        Set-Location "../../.."
    }

    "2" {
        Write-Host ""
        Write-Status "⚠ ATTENTION: Cette action supprimera toutes les données Keycloak existantes!" "Warning"
        $confirm = Read-Host "Êtes-vous sûr? (oui/non)"

        if ($confirm -eq "oui") {
            Write-Status "Arrêt et suppression de Keycloak..." "Info"

            Set-Location "backend-java/src/main/docker"
            docker compose -f keycloak.yml down -v

            Write-Host ""
            Write-Status "Redémarrage avec configuration fraîche..." "Info"
            docker compose -f keycloak.yml up -d

            Write-Host ""
            Write-Status "Keycloak redémarré. Attendez 30 secondes pour l'import du realm..." "Success"
            Start-Sleep -Seconds 5

            Set-Location "../../.."
        } else {
            Write-Status "Opération annulée" "Info"
        }
    }

    "3" {
        Write-Host ""
        Write-Status "Affichage des logs Keycloak (Ctrl+C pour quitter)..." "Info"
        Start-Sleep -Seconds 2

        Set-Location "backend-java/src/main/docker"
        docker compose -f keycloak.yml logs -f --tail=100 keycloak
        Set-Location "../../.."
    }

    "4" {
        Write-Host ""
        Write-Host "--- Configuration Backend Spring Boot ---" -ForegroundColor Cyan

        $appYml = "backend-java/src/main/resources/application.yml"
        if (Test-Path $appYml) {
            Write-Status "Lecture de $appYml..." "Info"

            $content = Get-Content $appYml -Raw

            # Extraire les informations OAuth2
            Write-Host ""
            Write-Host "Configuration OAuth2:" -ForegroundColor Yellow

            if ($content -match "issuer-uri:\s*(.+)") {
                Write-Host "  Issuer URI: $($Matches[1])" -ForegroundColor Gray
            }

            if ($content -match "client-id:\s*(.+)") {
                Write-Host "  Client ID: $($Matches[1])" -ForegroundColor Gray
            }

            if ($content -match "client-secret:\s*(.+)") {
                Write-Host "  Client Secret: $($Matches[1])" -ForegroundColor Gray
            }

            Write-Host ""
            Write-Host "Cette configuration doit correspondre à celle de Keycloak!" -ForegroundColor Yellow
        } else {
            Write-Status "Fichier $appYml non trouvé" "Error"
        }
    }

    "5" {
        Write-Host ""
        Write-Status "Ouverture de l'Admin Console Keycloak..." "Info"
        Write-Host ""
        Write-Host "URL: http://localhost:9083/admin" -ForegroundColor Cyan
        Write-Host "Username: admin" -ForegroundColor Cyan
        Write-Host "Password: admin" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Naviguez vers: Clients → bdqm-backend" -ForegroundColor Yellow
        Write-Host ""

        Start-Process "http://localhost:9083/admin"
    }

    "6" {
        Write-Host ""
        Write-Status "Le guide complet est disponible dans KEYCLOAK_CONFIGURATION_FIX.md" "Info"

        if (Test-Path "KEYCLOAK_CONFIGURATION_FIX.md") {
            $openFile = Read-Host "Voulez-vous ouvrir le fichier? (oui/non)"
            if ($openFile -eq "oui") {
                Start-Process "KEYCLOAK_CONFIGURATION_FIX.md"
            }
        }
    }

    "7" {
        Write-Host ""
        Write-Status "Au revoir!" "Info"
        exit 0
    }

    default {
        Write-Status "Choix invalide" "Error"
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Informations Utiles" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "URLs:" -ForegroundColor Yellow
Write-Host "  Admin Console Keycloak: http://localhost:9083/admin" -ForegroundColor Gray
Write-Host "  Backend Spring Boot: http://localhost:8080" -ForegroundColor Gray
Write-Host "  Frontend: http://localhost:5174" -ForegroundColor Gray
Write-Host ""
Write-Host "Credentials Admin Keycloak:" -ForegroundColor Yellow
Write-Host "  Username: admin" -ForegroundColor Gray
Write-Host "  Password: admin" -ForegroundColor Gray
Write-Host ""
Write-Host "Utilisateurs Application:" -ForegroundColor Yellow
Write-Host "  admin@bsic.ci / admin123 (ADMIN)" -ForegroundColor Gray
Write-Host "  auditor@bsic.ci / auditor123 (AUDITOR)" -ForegroundColor Gray
Write-Host "  agency1@bsic.ci / agency123 (AGENCY_USER)" -ForegroundColor Gray
Write-Host ""
Write-Host "Client OAuth2:" -ForegroundColor Yellow
Write-Host "  Client ID: bdqm-backend" -ForegroundColor Gray
Write-Host "  Client Secret: mM84Od4Uy10A0HImckJq4ARj29SLOPvp" -ForegroundColor Gray
Write-Host ""
Write-Host "Pour plus d'aide, consultez KEYCLOAK_CONFIGURATION_FIX.md" -ForegroundColor Cyan
