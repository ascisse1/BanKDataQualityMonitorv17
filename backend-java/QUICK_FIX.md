# Fix Rapide - Problème de Compilation

## Solution Simple (Recommandée)

Exécutez ce script automatisé depuis PowerShell:

```powershell
cd backend-java
.\fix-compilation.ps1
```

Le script va automatiquement:
1. Nettoyer tous les caches
2. Vérifier Java et Maven
3. Recompiler le projet

## Solution Manuelle (Si le script échoue)

```powershell
# 1. Nettoyer les caches
Remove-Item -Recurse -Force target, .m2 -ErrorAction SilentlyContinue

# 2. Nettoyer le cache Maven global du projet
Remove-Item -Recurse -Force $env:USERPROFILE\.m2\repository\com\bsic -ErrorAction SilentlyContinue

# 3. Recompiler
mvn clean compile -U -DskipTests
```

## Si Ça Ne Fonctionne Toujours Pas

### Option 1: Nettoyer TOUT le cache Maven

```powershell
Remove-Item -Recurse -Force $env:USERPROFILE\.m2\repository
mvn clean install -U -DskipTests
```

### Option 2: Vérifier votre environnement

```powershell
# Java doit être version 17
java -version

# Maven doit être 3.6+
mvn -version

# Si Java n'est pas 17, définissez JAVA_HOME
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"  # Ajustez le chemin
```

## Après la Compilation Réussie

Démarrez le serveur:

```powershell
mvn spring-boot:run
```

Le serveur devrait démarrer sur http://localhost:8080

## Besoin d'Aide?

Consultez `FIX_LOMBOK_ISSUE.md` pour un guide détaillé de dépannage.
