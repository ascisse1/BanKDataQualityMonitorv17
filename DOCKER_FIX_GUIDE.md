# Guide de Résolution - Problèmes Docker

## Problèmes Identifiés

### 1. Docker Intercepté par node_modules

Un script `docker.ps1` dans votre dossier `node_modules` intercepte toutes vos commandes Docker, causant :
- `docker ps` affiche "Saved file tree to doc-filelist.js"
- `docker --version` retourne "1.0.0" au lieu de la vraie version
- Toutes les commandes Docker sont redirigées vers ce script

### 2. Erreur de Credentials Docker

```
error getting credentials - err: exec: "docker-credential-desktop": executable file not found in %PATH%
```

Cette erreur empêche Docker de télécharger les images nécessaires.

## Solutions Rapides

### Étape 1 : Corriger les Credentials Docker

```powershell
# Exécuter le script de correction
.\fix-docker-credentials.ps1
```

Ce script va :
- Désactiver le credential helper Docker qui cause l'erreur
- Créer une sauvegarde de votre configuration actuelle
- Configurer Docker pour fonctionner sans credential helper

### Étape 2 : Démarrer les Services

```powershell
# Démarrer tous les services
.\docker-start.ps1

# OU démarrer uniquement PostgreSQL et Keycloak
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d postgres-keycloak keycloak
```

## Solutions Détaillées

### Solution 1 : Utiliser les Scripts Mis à Jour (RECOMMANDÉ)

Tous les scripts PowerShell ont été mis à jour pour utiliser le vrai Docker :

```powershell
# Démarrer les services
.\docker-start.ps1

# Arrêter les services
.\docker-stop.ps1

# Reconstruire les services
.\docker-rebuild.ps1

# Voir les logs
.\docker-logs.ps1 backend
```

### Solution 2 : Utiliser le Chemin Complet de Docker

Pour utiliser Docker directement en ligne de commande :

```powershell
# Au lieu de : docker compose up -d
# Utilisez :
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d

# Vérifier l'état des conteneurs
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Voir les logs
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs -f backend
```

### Solution 3 : Créer un Alias PowerShell

Ajoutez cet alias à votre profil PowerShell pour faciliter l'utilisation :

```powershell
# Ouvrir le profil PowerShell
notepad $PROFILE

# Ajouter cette ligne :
Set-Alias -Name docker-real -Value "C:\Program Files\Docker\Docker\resources\bin\docker.exe"

# Ensuite, utilisez :
docker-real compose up -d
```

### Solution 4 : Identifier et Désinstaller le Package Problématique

Trouvez quel package npm installe ce script `docker.ps1` :

```powershell
# Chercher le package responsable
Get-ChildItem -Path .\node_modules -Recurse -Filter "docker.ps1" | Select-Object FullName

# Une fois identifié, vous pouvez envisager de le désinstaller
# npm uninstall [nom-du-package]
```

## Démarrage Rapide - PostgreSQL et Keycloak

Pour démarrer uniquement PostgreSQL et Keycloak :

```powershell
# Utiliser le chemin complet
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d postgres-keycloak keycloak

# Vérifier qu'ils sont démarrés
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Voir les logs
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs -f postgres-keycloak
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs -f keycloak
```

## Démarrage de Tous les Services

```powershell
# Option 1 : Utiliser le script (RECOMMANDÉ)
.\docker-start.ps1

# Option 2 : Utiliser Docker directement
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d
```

## Vérification de l'État

```powershell
# Vérifier les conteneurs en cours d'exécution
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Vérifier les logs d'un service spécifique
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs -f [nom-du-service]

# Services disponibles :
# - mysql
# - postgres-keycloak
# - keycloak
# - redis
# - backend
# - frontend
# - prometheus
# - grafana
```

## URLs d'Accès

Une fois les services démarrés :

- **Frontend** : http://localhost
- **Backend API** : http://localhost:8080
- **Keycloak** : http://localhost:8180
- **Grafana** : http://localhost:3000
- **Prometheus** : http://localhost:9090

## Identifiants par Défaut

- **Keycloak Admin** : admin / admin
- **Grafana** : admin / admin
- **Application Admin** : admin / admin123

## Dépannage Rapide

### Erreur de Credentials

Si vous voyez l'erreur `docker-credential-desktop: executable file not found`:

```powershell
# Solution 1 : Utiliser le script de correction
.\fix-docker-credentials.ps1

# Solution 2 : Modification manuelle
# Créer/éditer le fichier : C:\Users\[VotreNom]\.docker\config.json
# Contenu :
{
  "auths": {},
  "credsStore": ""
}
```

Ensuite, redémarrer Docker Desktop et réessayer.

### Erreur : "invalid character 'ï' looking for beginning of value"

Cette erreur indique un problème d'encodage dans le fichier `config.json`.

```powershell
# Solution 1 : Supprimer et recréer
Remove-Item $env:USERPROFILE\.docker\config.json
.\fix-docker-credentials.ps1

# Solution 2 : Créer manuellement avec le bon encodage
# Utiliser un éditeur comme Notepad++ avec encodage ASCII
```

### Port MySQL 3306 Déjà Utilisé

Si Docker ne peut pas démarrer MySQL car le port 3306 est occupé :

```powershell
# Identifier le processus
.\find-port-process.ps1

# Arrêter le processus automatiquement
.\kill-mysql-port.ps1

# OU arrêter manuellement avec l'ID du processus
Stop-Process -Id [PROCESS_ID] -Force
```

Alternatives :
- Arrêter votre instance MySQL locale si vous en avez une
- Modifier le port dans `.env` : `MYSQL_PORT=3307`

### Le conteneur Keycloak ne démarre pas

```powershell
# Vérifier les logs
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs keycloak

# Redémarrer uniquement Keycloak
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose restart keycloak
```

### PostgreSQL ne se connecte pas

```powershell
# Vérifier l'état du conteneur
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps postgres-keycloak

# Vérifier les logs
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs postgres-keycloak

# Tester la connexion
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose exec postgres-keycloak psql -U keycloak -d keycloak -c "\l"
```

### Nettoyer et Redémarrer

```powershell
# Arrêter tous les services
.\docker-stop.ps1

# Nettoyer complètement (ATTENTION : supprime les données)
.\docker-stop.ps1 -volumes

# Redémarrer
.\docker-start.ps1
```

## Notes Importantes

1. **Ne pas utiliser `docker-compose`** - La nouvelle syntaxe est `docker compose` (sans tiret)
2. **Toujours utiliser les scripts ou le chemin complet** - Pour éviter l'interception par node_modules
3. **Docker Desktop doit être démarré** - Vérifiez que Docker Desktop tourne avant d'exécuter les commandes
