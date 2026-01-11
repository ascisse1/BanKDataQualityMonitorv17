# Solution Complète - Problème de Compilation

## Diagnostic

Vous avez des **fichiers model dupliqués** sur Windows qui créent des conflits:
- Fichiers dans `model/` (racine) qui sont en conflit avec ceux dans `model/mysql/` et `model/informix/`
- Ces duplications empêchent la compilation

## Solution Rapide (2 Étapes)

### Étape 1: Nettoyer les Fichiers Dupliqués

```powershell
cd backend-java
.\clean-duplicate-models.ps1
```

Ce script va supprimer les fichiers dupliqués dans `model/` (racine).

### Étape 2: Recompiler

```powershell
mvn clean compile -U -DskipTests
```

## Solution Manuelle (Si le Script Échoue)

Si vous ne pouvez pas exécuter le script PowerShell, supprimez manuellement ces fichiers **UNIQUEMENT s'ils existent dans `src\main\java\com\bsic\dataqualitybackend\model\`** (à la racine, PAS dans mysql/ ou informix/):

```powershell
# Vérifiez d'abord si ces fichiers existent dans model/ (racine)
$modelPath = "src\main\java\com\bsic\dataqualitybackend\model"

# Supprimez UNIQUEMENT les fichiers à la racine de model/ (pas ceux dans model/mysql/ ou model/informix/)
Remove-Item "$modelPath\Ticket.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\User.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\TicketComment.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\TicketIncident.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\Agency.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\Anomaly.java" -ErrorAction SilentlyContinue
Remove-Item "$modelPath\Kpi.java" -ErrorAction SilentlyContinue

# Puis recompiler
mvn clean compile -U -DskipTests
```

## Vérification des Fichiers

Les fichiers doivent exister **UNIQUEMENT** dans ces emplacements:

### MySQL Models (Transactionnel)
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/Ticket.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/User.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/TicketComment.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/TicketIncident.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/Kpi.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/mysql/ValidationRule.java` ✓

### Informix Models (CBS Read-Only)
- `src/main/java/com/bsic/dataqualitybackend/model/informix/Agency.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/informix/Anomaly.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/informix/Client.java` ✓
- `src/main/java/com/bsic/dataqualitybackend/model/informix/FatcaClient.java` ✓

## Après la Compilation Réussie

```powershell
# Démarrer l'application
mvn spring-boot:run

# Ou compiler un JAR
mvn clean install -DskipTests
```

L'application démarrera sur **http://localhost:8080**

## Architecture de la Base de Données

```
MySQL (Primary Datasource)
├── Users, Authentication
├── Tickets, Comments, History
├── RPA Jobs, KPIs
└── Validation Rules

Informix CBS (Secondary Read-Only)
├── Agencies, Clients
├── Anomalies, FATCA Clients
└── Correction Stats, Data Load History
```

## Si Problème Persiste

1. Vérifiez qu'aucun fichier n'existe dans `model/` (racine):
   ```powershell
   Get-ChildItem src\main\java\com\bsic\dataqualitybackend\model\*.java
   # Ne devrait rien retourner
   ```

2. Vérifiez Java 17:
   ```powershell
   java -version
   # Doit afficher version 17.x.x
   ```

3. Nettoyage complet:
   ```powershell
   Remove-Item -Recurse -Force target
   Remove-Item -Recurse -Force $env:USERPROFILE\.m2\repository\com\bsic
   mvn clean compile -U -DskipTests
   ```
