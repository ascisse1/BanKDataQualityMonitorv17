# Démarrage Docker - Guide Express

## Vous avez des erreurs Docker ?

### Solution en 2 commandes :

```powershell
# 1. Corriger tous les problèmes
.\fix-all-docker-issues.ps1

# 2. Démarrer les services
.\docker-start.ps1
```

Attendez 30 secondes et vérifiez :

```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps
```

## Accès aux Services

Une fois démarré, accédez à :

| Service | URL | Identifiants |
|---------|-----|--------------|
| **Frontend** | http://localhost | admin / admin123 |
| **Backend API** | http://localhost:8080 | - |
| **Keycloak** | http://localhost:8180 | admin / admin |
| **Grafana** | http://localhost:3000 | admin / admin |
| **Prometheus** | http://localhost:9090 | - |

## Problèmes Courants

### Rien ne se passe ?

```powershell
# Vérifier que Docker Desktop est démarré
# Puis relancer
.\fix-all-docker-issues.ps1
.\docker-start.ps1
```

### Erreur "permission denied" ?

```powershell
# Exécuter PowerShell en tant qu'Administrateur
# Puis relancer les commandes
```

### MySQL ne démarre pas ?

Le port 3306 est probablement utilisé par un autre MySQL.

```powershell
# Vérifier quel processus utilise le port
.\find-port-process.ps1

# Option 1 : Essayer d'arrêter normalement
.\kill-mysql-port.ps1

# Option 2 : Arrêter en tant qu'administrateur (recommandé)
.\kill-mysql-as-admin.ps1

# Option 3 : Arrêter le service MySQL Windows
.\stop-mysql-service.ps1

# Redémarrer Docker
.\docker-start.ps1
```

**Note**: Si vous voyez "Access denied", vous devez exécuter PowerShell en tant qu'administrateur.

### MySQL redémarre sans cesse ?

Si MySQL affiche "Restarting (1)" ou "unhealthy" :

```powershell
# 1. Diagnostiquer
.\diagnose-mysql.ps1

# 2. Voir les logs pour l'erreur exacte
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs mysql

# 3. Solution : Supprimer le volume corrompu
.\fix-mysql-volume.ps1
```

Voir le guide complet : `MYSQL_TROUBLESHOOTING.md`

### Voir les logs d'un service ?

```powershell
# Tous les services
.\docker-logs.ps1

# Un service spécifique
.\docker-logs.ps1 backend
.\docker-logs.ps1 mysql
.\docker-logs.ps1 keycloak
```

## Commandes Utiles

```powershell
# Arrêter tous les services
.\docker-stop.ps1

# Reconstruire les services
.\docker-rebuild.ps1

# Diagnostic complet
.\docker-diagnose.ps1

# État des services
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Redémarrer un service spécifique
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose restart backend
```

## Besoin de Plus d'Aide ?

Consultez les guides détaillés :
- **START_HERE.md** - Guide complet de démarrage
- **QUICK_FIX.md** - Solutions aux problèmes courants
- **DOCKER_FIX_GUIDE.md** - Guide de résolution approfondi
