# MySQL Container Troubleshooting Guide

## Symptôme

Le conteneur MySQL redémarre continuellement et affiche le statut "Restarting (1)" ou "unhealthy".

```
bsic-mysql    mysql:8.0    "docker-entrypoint.s…"    Restarting (1) 36 seconds ago
```

## Diagnostic Rapide

```powershell
# Voir les logs MySQL pour identifier le problème
.\diagnose-mysql.ps1
```

Ce script va afficher :
- Le statut du conteneur
- Les derniers logs (où se trouve l'erreur)
- Les volumes MySQL
- Les détails du health check

## Causes Communes et Solutions

### 1. Données Corrompues du Volume MySQL

**Symptôme dans les logs** :
```
[ERROR] InnoDB: corrupted page
[ERROR] InnoDB: unable to open database
```

**Solution** :
```powershell
.\fix-mysql-volume.ps1
```

Ce script va :
1. Arrêter MySQL proprement
2. Supprimer le conteneur
3. Supprimer le volume de données
4. Recréer MySQL avec un volume vierge

**ATTENTION** : Cela supprime toutes les données MySQL !

### 2. Conflit avec MySQL Windows

**Symptôme dans les logs** :
```
bind: address already in use
```

**Solution** :
```powershell
.\kill-mysql-as-admin.ps1
```

### 3. Permissions Insuffisantes

**Symptôme dans les logs** :
```
[ERROR] Cannot start server: Permission denied
[ERROR] Failed to set datadir
```

**Solution** :
```powershell
# Supprimer complètement MySQL et recréer
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose down mysql
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume prune -f
.\docker-start.ps1
```

### 4. Mémoire Insuffisante

**Symptôme dans les logs** :
```
[ERROR] InnoDB: Cannot allocate memory
OOM killed
```

**Solution** :
Augmenter la mémoire Docker Desktop :
1. Docker Desktop > Settings > Resources
2. Augmenter Memory à au moins 4GB
3. Apply & Restart

### 5. Incompatibilité de Version

**Symptôme** :
Le volume MySQL a été créé avec une version différente de MySQL 8.0

**Solution** :
```powershell
.\fix-mysql-volume.ps1
```

## Commandes de Diagnostic Manuel

### Voir les logs en temps réel
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs -f mysql
```

Appuyez sur `Ctrl+C` pour arrêter.

### Voir tous les logs MySQL
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose logs mysql
```

### Vérifier le statut du conteneur
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps mysql
```

### Vérifier l'état de santé
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" inspect bsic-mysql --format='{{json .State.Health}}' | ConvertFrom-Json | Format-List
```

### Inspecter le volume MySQL
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume ls | Select-String mysql
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume inspect bank-data-quality-monitor-v16_mysql-data
```

## Solution Radicale (Clean Slate)

Si rien ne fonctionne, réinitialiser complètement :

```powershell
# 1. Arrêter tout
.\docker-stop.ps1

# 2. Supprimer tous les conteneurs et volumes
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose down -v

# 3. Nettoyer Docker
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" system prune -af --volumes

# 4. Redémarrer
.\docker-start.ps1
```

**ATTENTION** : Cela supprime TOUTES les données de TOUS les services !

## Vérification Post-Fix

Une fois MySQL démarré avec succès :

```powershell
# Vérifier que MySQL est healthy
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Devrait afficher :
# bsic-mysql    mysql:8.0    Up X minutes (healthy)

# Tester la connexion
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" exec bsic-mysql mysql -uroot -prootpassword -e "SELECT 1"
```

## Initialiser le Schéma

Après avoir fixé MySQL :

```powershell
# Initialiser la base de données
npm run db:init

# Ou manuellement :
npm run setup:mysql
npm run seed:mysql
```

## Besoin d'Aide Supplémentaire ?

1. **Exécutez le diagnostic** :
   ```powershell
   .\diagnose-mysql.ps1
   ```

2. **Examinez les logs** - L'erreur exacte est dans les logs MySQL

3. **Vérifiez Docker Desktop** - Assurez-vous qu'il a assez de ressources

4. **Redémarrez Docker Desktop** - Parfois un simple redémarrage résout tout

## Questions Fréquentes

### Q: Puis-je utiliser mon MySQL Windows existant au lieu de Docker ?

Oui, mais ce n'est pas recommandé. Si vous voulez vraiment :

1. Arrêtez le conteneur MySQL :
   ```powershell
   & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose stop mysql
   ```

2. Modifiez `.env` :
   ```
   MYSQL_HOST=localhost
   MYSQL_PORT=3306
   ```

3. Démarrez les autres services sans MySQL :
   ```powershell
   & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d backend frontend
   ```

### Q: Le volume MySQL prend-il beaucoup d'espace ?

Vérifiez la taille :
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" system df -v
```

Pour nettoyer les vieux volumes :
```powershell
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" volume prune
```

### Q: Comment sauvegarder mes données MySQL avant de les supprimer ?

```powershell
# Créer un backup
.\docker-backup.ps1

# Ou manuellement :
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" exec bsic-mysql mysqldump -uroot -prootpassword --all-databases > backup.sql
```

Pour restaurer :
```powershell
Get-Content backup.sql | & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" exec -i bsic-mysql mysql -uroot -prootpassword
```
