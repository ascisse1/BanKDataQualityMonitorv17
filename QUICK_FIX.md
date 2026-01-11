# Correction Rapide - Docker

## Vous êtes ici car vous avez des erreurs ?

## Solution Ultra-Rapide (1 commande)

```powershell
.\fix-all-docker-issues.ps1
```

Puis :

```powershell
.\docker-start.ps1
```

C'est tout ! Si ça ne fonctionne pas, suivez les étapes détaillées ci-dessous.

---

## Solution Détaillée

Suivez ces étapes dans l'ordre :

## Étape 1 : Corriger les Credentials Docker

```powershell
# Supprimer l'ancien fichier config s'il existe
Remove-Item $env:USERPROFILE\.docker\config.json -ErrorAction SilentlyContinue

# Recréer avec le bon encodage
.\fix-docker-credentials.ps1
```

## Étape 2 : Libérer le Port MySQL

```powershell
# Option 1 : Arrêter le processus (peut nécessiter admin)
.\kill-mysql-port.ps1

# Option 2 : Si ça ne fonctionne pas, exécuter en tant qu'administrateur
.\kill-mysql-as-admin.ps1

# Option 3 : Arrêter le service MySQL
.\stop-mysql-service.ps1
```

## Étape 3 : Démarrer les Services

```powershell
# Arrêter tous les conteneurs existants
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose down

# Redémarrer
.\docker-start.ps1
```

## Si MySQL Redémarre Continuellement

MySQL affiche "Restarting (1)" ? C'est généralement un problème de volume corrompu.

```powershell
# Diagnostiquer le problème
.\diagnose-mysql.ps1

# Réparer MySQL (supprime les données et recrée)
.\fix-mysql-volume.ps1

# Redémarrer tous les services
.\docker-start.ps1
```

**Note** : Voir `MYSQL_TROUBLESHOOTING.md` pour plus de détails.

## Étape 4 : Vérifier

```powershell
# Voir l'état
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps

# Voir les logs si problème
.\docker-logs.ps1
```

## Services Essentiels

Si vous voulez juste PostgreSQL et Keycloak :

```powershell
# Démarrer uniquement ces services
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose up -d postgres-keycloak keycloak

# Attendre 30 secondes

# Vérifier
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose ps
```

## Erreurs Fréquentes et Solutions

### "docker-credential-desktop: executable file not found"
→ Exécuter Étape 1

### "invalid character 'ï' looking for beginning of value"
→ Exécuter Étape 1

### "port 3306: bind: Only one usage"
→ Exécuter Étape 2

### "MySQL container keeps restarting"
→ Vérifier les logs : `.\docker-logs.ps1 mysql`

### "Keycloak ne démarre pas"
→ Attendre que PostgreSQL soit prêt (30-60 secondes)
→ Vérifier : `.\docker-logs.ps1 postgres-keycloak`

## Toujours des Problèmes ?

```powershell
# Nettoyage complet (ATTENTION : supprime les données)
& "C:\Program Files\Docker\Docker\resources\bin\docker.exe" compose down -v

# Reconstruire tout
.\docker-rebuild.ps1
```

## Besoin d'Aide ?

1. Exécutez le diagnostic : `.\docker-diagnose.ps1`
2. Partagez la sortie pour obtenir de l'aide
3. Consultez `START_HERE.md` pour le guide complet
