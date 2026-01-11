# Solution Rapide - Conflit Port MySQL 3306

## Problème Actuel

```
Error: ports are not available: exposing port TCP 0.0.0.0:3306
bind: Only one usage of each socket address is normally permitted.
```

**Cause** : Un service MySQL est déjà en cours d'exécution sur le port 3306 de votre machine Windows.

---

## 🚀 Solution Rapide (Recommandée)

### Étape 1 : Diagnostiquer le conflit
```powershell
.\fix-mysql-port-conflict.ps1
```

Ce script identifie quel processus utilise le port 3306.

---

### Étape 2 : Arrêter le MySQL local

**Ouvrez PowerShell en ADMINISTRATEUR** et exécutez :

```powershell
# Arrêter le service MySQL
Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force

# Vérifier qu'il est bien arrêté
Get-Service | Where-Object { $_.Name -like '*mysql*' }
```

**Alternative rapide** : Ouvrez le Gestionnaire des Services Windows
1. `Win + R` → tapez `services.msc` → Entrée
2. Cherchez "MySQL" dans la liste
3. Clic droit → **Arrêter**

---

### Étape 3 : Démarrer les services Docker

```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
```

Vous devriez voir :
```
✔ Container bdqm-mysql-1     Running
✔ Container bdqm-keycloak-1  Running
✔ Container ankataa-redis    Running
```

---

### Étape 4 : Démarrer le Backend Spring Boot

```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

Attendez le message :
```
Started DataQualityBackendApplication in XX seconds
```

---

### Étape 5 : Vérifier avec le test

```powershell
# Retourner à la racine du projet
cd ..
.\test-keycloak.ps1
```

Si tout est OK, vous verrez :
```
========================================
TOUS LES TESTS RÉUSSIS !
========================================
```

---

### Étape 6 : Démarrer le Frontend

```powershell
npm run dev
```

Ouvrez http://localhost:5174 et connectez-vous avec **admin@bsic.ci** / **admin123**

---

## ⚙️ Autres Solutions

### Option 2 : Changer le port Docker MySQL vers 3307

Si vous voulez garder votre MySQL local actif :

1. **Éditez** `backend-java/src/main/docker/mysql.yml` :
```yaml
ports:
  - '3307:3306'  # Au lieu de '3306:3306'
```

2. **Éditez** `.env` :
```env
DB_PORT=3307  # Au lieu de 3306
```

3. **Redémarrez** :
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml down
docker-compose -f src/main/docker/services.yml up -d
```

---

### Option 3 : Utiliser votre MySQL local

Si vous préférez utiliser votre MySQL existant :

1. **Créez la base de données** :
```powershell
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS bank_data_quality;"
```

2. **Vérifiez vos identifiants dans** `.env` :
```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=Bamako@2209
DB_NAME=bank_data_quality
```

3. **Démarrez uniquement Keycloak et Redis** :
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d keycloak redis
```

---

## 📋 Checklist de Démarrage

- [ ] Service MySQL local arrêté (ou port changé)
- [ ] Docker Compose démarré (MySQL, Keycloak, Redis)
- [ ] Backend Spring Boot démarré (port 8080)
- [ ] Test Keycloak réussi (`.\test-keycloak.ps1`)
- [ ] Frontend démarré (port 5174)
- [ ] Connexion réussie avec admin@bsic.ci

---

## 📝 Résumé Rapide

```powershell
# 1. Diagnostic
.\fix-mysql-port-conflict.ps1

# 2. Arrêter MySQL local (PowerShell ADMIN)
Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force

# 3. Docker Compose
cd backend-java
docker-compose -f src/main/docker/services.yml up -d

# 4. Backend Spring Boot
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"

# 5. Test (dans un autre terminal)
cd ..
.\test-keycloak.ps1

# 6. Frontend
npm run dev
```

Ouvrez http://localhost:5174 et connectez-vous!
