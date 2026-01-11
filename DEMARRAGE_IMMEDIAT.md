# DÉMARRAGE IMMÉDIAT - Application BDQM

## Situation Actuelle

✅ Docker Compose fonctionne (3 conteneurs actifs)  
🔧 Configuration MySQL synchronisée  
📝 Prêt à démarrer le backend Spring Boot

---

## Solution en 5 Étapes

### 1️⃣ Initialiser MySQL Docker

```powershell
.\init-docker-mysql.ps1
```

Ce script va :
- Vérifier que MySQL Docker est actif
- Créer la base de données `bdqm`
- Configurer les permissions

**Résultat attendu :**
```
========================================
INITIALISATION TERMINÉE
========================================
```

---

### 2️⃣ Démarrer le Backend Spring Boot

```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

**Attendez :** `Started DataQualityBackendApplication in XX seconds`

**Laissez cette fenêtre ouverte** (le backend doit rester actif)

---

### 3️⃣ Tester la Connexion

**Ouvrez un NOUVEAU PowerShell** et exécutez :

```powershell
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"
.\test-keycloak.ps1
```

**Résultat attendu :**
```
========================================
TOUS LES TESTS RÉUSSIS !
========================================
```

---

### 4️⃣ Démarrer le Frontend

**Dans le même nouveau PowerShell :**

```powershell
npm run dev
```

**Résultat attendu :**
```
VITE ready in XXX ms
➜  Local:   http://localhost:5174/
```

---

### 5️⃣ Se Connecter

1. Ouvrez votre navigateur : **http://localhost:5174**
2. Cliquez sur "Se connecter"
3. Utilisez : **admin@bsic.ci** / **admin123**
4. Vous serez redirigé vers le Dashboard

**C'EST PRÊT !** 🎉

---

## Configuration MySQL Docker

```
Host:     localhost
Port:     3306
Database: bdqm
User:     bdqm
Password: bdqm
```

**IMPORTANT:** Le fichier `.env` a été mis à jour avec ces credentials.

---

## Architecture

```
┌─────────────────┐
│  Frontend React │  Port 5174
│  (Vite)         │
└────────┬────────┘
         │ API calls
         ▼
┌─────────────────┐
│  Spring Boot    │  Port 8080
│  (Backend)      │
└────────┬────────┘
         │
    ┌────┴────┬─────────┬────────┐
    ▼         ▼         ▼        ▼
┌───────┐ ┌─────────┐ ┌──────┐ ┌───────┐
│ MySQL │ │Keycloak │ │Redis │ │Informix│
│ 3306  │ │  9083   │ │ 6379 │ │ (CBS) │
│(Docker)│ │(Docker) │ │(Docker)│       │
└───────┘ └─────────┘ └──────┘ └───────┘
```

---

## Commandes Rapides

### Docker Compose
```powershell
# Démarrer les services
cd backend-java
docker-compose -f src/main/docker/services.yml up -d

# Voir les logs
docker-compose -f src/main/docker/services.yml logs -f

# Arrêter les services
docker-compose -f src/main/docker/services.yml down
```

### Backend Spring Boot
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"

# Ou avec Maven wrapper
./mvnw spring-boot:run "-Dspring-boot.run.profiles=dev"
```

### Frontend
```powershell
npm run dev          # Démarrer le frontend
npm run build        # Build production
npm run lint         # Linter
```

### MySQL Docker
```powershell
# Se connecter au conteneur
docker exec -it bdqm-mysql-1 mysql -u bdqm -pbdqm

# Voir les bases de données
docker exec bdqm-mysql-1 mysql -u bdqm -pbdqm -e "SHOW DATABASES;"

# Exécuter une requête
docker exec bdqm-mysql-1 mysql -u bdqm -pbdqm bdqm -e "SELECT * FROM users LIMIT 5;"
```

---

## Si ça ne fonctionne pas...

### Erreur "Access denied for user"
```powershell
# Réinitialiser MySQL
.\init-docker-mysql.ps1
```

### Backend ne démarre pas
```powershell
# Vérifier les conteneurs Docker
docker ps

# Vérifier les logs MySQL
docker logs bdqm-mysql-1

# Vérifier le port 8080
Get-NetTCPConnection -LocalPort 8080
```

### Test Keycloak échoue
```powershell
# Vérifier Keycloak
docker logs bdqm-keycloak-1

# Tester manuellement
Invoke-WebRequest -Uri "http://localhost:9083" -UseBasicParsing
```

### Frontend ne démarre pas
```powershell
# Vérifier le port 5174
Get-NetTCPConnection -LocalPort 5174

# Nettoyer et réinstaller
Remove-Item -Recurse -Force node_modules
npm install
```

---

## Comptes de Test

| Email | Mot de passe | Rôle |
|-------|--------------|------|
| admin@bsic.ci | admin123 | ADMIN |
| auditor@bsic.ci | auditor123 | AUDITOR |
| agency1@bsic.ci | agency123 | AGENCY |

---

## Documentation

- `LISEZ_MOI_EN_PREMIER.md` - Index de tous les guides
- `SOLUTION_PORT_MYSQL.md` - Solutions pour conflits de port
- `GUIDE_AUTHENTIFICATION.md` - Architecture authentification
- `CLAUDE.md` - Configuration projet
- `README.md` - Documentation générale

---

## Récap Ultra-Rapide

```powershell
# Terminal 1 (Backend)
.\init-docker-mysql.ps1
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"

# Terminal 2 (Frontend)
.\test-keycloak.ps1
npm run dev

# Navigateur
# http://localhost:5174
# admin@bsic.ci / admin123
```

**Bonne chance !** 🚀
