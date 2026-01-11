# DÉMARRAGE IMMÉDIAT - 6 Étapes

## Problème Actuel
- ❌ Port 3306 (MySQL) déjà utilisé
- ❌ Backend Spring Boot non démarré

---

## Solution en 6 Étapes

### 1️⃣ Arrêter MySQL Local

**Ouvrez PowerShell en ADMINISTRATEUR** (clic droit → Exécuter en tant qu'administrateur)

```powershell
Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force
```

**OU** via l'interface Windows :
- `Win + R` → `services.msc` → Entrée
- Trouvez "MySQL" → Clic droit → Arrêter

---

### 2️⃣ Démarrer Docker Compose

```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
```

**Résultat attendu :**
```
✔ Container bdqm-mysql-1     Running
✔ Container bdqm-keycloak-1  Running  
✔ Container ankataa-redis    Running
```

---

### 3️⃣ Démarrer le Backend Spring Boot

**Dans le même PowerShell :**

```powershell
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

**Attendez :** `Started DataQualityBackendApplication in XX seconds`

**Laissez cette fenêtre ouverte** (le backend doit rester actif)

---

### 4️⃣ Tester la Connexion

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

### 5️⃣ Démarrer le Frontend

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

### 6️⃣ Se Connecter

1. Ouvrez votre navigateur : **http://localhost:5174**
2. Cliquez sur "Se connecter"
3. Utilisez : **admin@bsic.ci** / **admin123**
4. Vous serez redirigé vers le Dashboard

**C'EST PRÊT !** 🎉

---

## Si ça ne fonctionne pas...

### Diagnostic Automatique
```powershell
.\fix-mysql-port-conflict.ps1
```

### Vérifications Manuelles

**Port 3306 libre ?**
```powershell
Get-NetTCPConnection -LocalPort 3306
# Si une ligne apparaît, le port est encore occupé
```

**Docker tourne ?**
```powershell
docker ps
# Doit afficher 3 conteneurs (mysql, keycloak, redis)
```

**Backend accessible ?**
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/api/actuator/health"
# Doit retourner status 200
```

---

## Récap des Commandes

```powershell
# Terminal 1 (PowerShell ADMIN)
Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force

# Terminal 2 (Backend)
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
# LAISSER OUVERT

# Terminal 3 (Frontend + Test)
cd ..
.\test-keycloak.ps1
npm run dev
# LAISSER OUVERT

# Navigateur
# http://localhost:5174
```

---

## Comptes de Test

| Email | Mot de passe | Rôle |
|-------|--------------|------|
| admin@bsic.ci | admin123 | ADMIN |
| auditor@bsic.ci | auditor123 | AUDITOR |
| agency1@bsic.ci | agency123 | AGENCY |

---

## Documentation Complète

- `SOLUTION_PORT_MYSQL.md` - Solutions détaillées pour le conflit de port
- `DEMARRAGE_RAPIDE_AUTH.md` - Guide authentification
- `GUIDE_AUTHENTIFICATION.md` - Architecture complète
- `fix-mysql-port-conflict.ps1` - Script de diagnostic

---

**En cas de problème, consultez `SOLUTION_PORT_MYSQL.md` pour des solutions alternatives.**
