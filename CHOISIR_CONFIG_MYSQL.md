# 🎯 Choisir Votre Configuration MySQL

Vous avez **3 options** pour configurer MySQL. Choisissez celle qui vous convient.

---

## 📊 Comparaison Rapide

| Option | MySQL | Port | Droits Admin | Script | Recommandé |
|--------|-------|------|--------------|--------|------------|
| **1. MySQL Local** | Local | 3306 | Non | `start-mysql-local.ps1` | ⭐⭐⭐⭐⭐ |
| **2. Docker MySQL** | Docker | 3306 | Oui (arrêter local) | `start-application.ps1` | ⭐⭐⭐⭐ |
| **3. Docker Port 3307** | Docker | 3307 | Non | `start-with-port-3307.ps1` | ⭐⭐⭐ |

---

## 🏆 Option 1 : MySQL Local (RECOMMANDÉ POUR VOUS)

**Utilise votre MySQL local (port 3306) - Pas de Docker MySQL**

### ✅ Avantages
- ✨ Pas de conflit de port
- ✨ Pas besoin de droits admin
- ✨ Données persistantes
- ✨ Performance native
- ✨ Utilise votre installation existante

### ❌ Inconvénients
- MySQL doit être installé (déjà fait chez vous)
- Configuration manuelle du mot de passe

### 🚀 Démarrage

```powershell
.\start-mysql-local.ps1
```

**Docker lance :** Keycloak + Redis  
**MySQL :** Votre installation locale (3306)

### 📖 Documentation
→ **`MYSQL_LOCAL_SETUP.md`** - Guide complet

---

## 🐳 Option 2 : Docker MySQL (Port Standard)

**Tout dans Docker - MySQL sur port 3306**

### ✅ Avantages
- Configuration standardisée
- Environnement isolé
- Facile à réinitialiser

### ❌ Inconvénients
- ⚠️ **Nécessite droits admin** pour arrêter MySQL local
- Conflit avec MySQL local (port 3306)

### 🚀 Démarrage

**PowerShell EN ADMINISTRATEUR :**
```powershell
Stop-Service -Name MySQL80 -Force
.\start-application.ps1
```

**Docker lance :** MySQL + Keycloak + Redis  
**MySQL Local :** Arrêté

### 📖 Documentation
→ **`SOLUTION_IMMEDIATE.md`** - Guide complet

---

## 🔀 Option 3 : Docker MySQL Port 3307

**Docker MySQL sur port alternatif - Les deux MySQL actifs**

### ✅ Avantages
- Pas besoin de droits admin
- MySQL local peut rester actif
- Deux bases MySQL indépendantes

### ❌ Inconvénients
- Port non-standard (3307)
- Configuration dupliquée

### 🚀 Démarrage

```powershell
.\start-with-port-3307.ps1
```

**Docker lance :** MySQL (3307) + Keycloak + Redis  
**MySQL Local :** Reste actif (3306)

### 📖 Documentation
→ **`SOLUTION_IMMEDIATE.md`** - Section port 3307

---

## 🎯 Quelle Option Choisir ?

### Pour votre situation :

**Vous avez dit :**  
> "je dois utiliser le mysql local et non celui de docker"

**Recommandation :** **Option 1 - MySQL Local** ⭐⭐⭐⭐⭐

**Script à utiliser :**
```powershell
.\start-mysql-local.ps1
```

---

## 📋 Tableau de Décision

| Situation | Option Recommandée |
|-----------|-------------------|
| Je veux utiliser mon MySQL local | **Option 1** |
| Je ne peux pas obtenir droits admin | **Option 1** ou **Option 3** |
| Je veux environnement Docker pur | **Option 2** |
| J'ai besoin des deux MySQL actifs | **Option 3** |
| Je débute avec le projet | **Option 1** |
| Production / CI/CD | **Option 2** |

---

## 🔧 Configuration par Option

### Option 1 - MySQL Local

**Fichiers de config :**
```
.env.mysql-local                              → .env
backend-java/src/main/docker/services-sans-mysql.yml
backend-java/src/main/resources/application-local.yml
```

**Commande backend :**
```powershell
mvn spring-boot:run "-Dspring-boot.run.profiles=local"
```

**Ports utilisés :**
- MySQL Local: `3306`
- Backend: `8080`
- Frontend: `5174`
- Keycloak: `9083`
- Redis: `6379`

---

### Option 2 - Docker MySQL (3306)

**Fichiers de config :**
```
.env
backend-java/src/main/docker/services.yml
backend-java/src/main/resources/application-dev.yml
```

**Commande backend :**
```powershell
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

**Ports utilisés :**
- MySQL Docker: `3306`
- Backend: `8080`
- Frontend: `5174`
- Keycloak: `9083`
- Redis: `6379`

---

### Option 3 - Docker MySQL (3307)

**Fichiers de config :**
```
.env.port3307                                → .env
backend-java/src/main/docker/services-3307.yml
backend-java/src/main/resources/application-dev-3307.yml
```

**Commande backend :**
```powershell
mvn spring-boot:run "-Dspring-boot.run.profiles=dev-3307"
```

**Ports utilisés :**
- MySQL Docker: `3307`
- MySQL Local: `3306` (reste actif)
- Backend: `8080`
- Frontend: `5174`
- Keycloak: `9083`
- Redis: `6379`

---

## 🚀 Démarrage Rapide par Option

### Option 1 (MySQL Local) ✨
```powershell
.\start-mysql-local.ps1
# Attendez le prompt puis tapez: o
```

### Option 2 (Docker MySQL)
```powershell
# PowerShell ADMIN
Stop-Service -Name MySQL80 -Force
.\start-application.ps1
```

### Option 3 (Port 3307)
```powershell
.\start-with-port-3307.ps1
# Attendez le prompt puis tapez: o
```

---

## ✅ Vérification Après Démarrage

### Pour toutes les options :

**1. Services Docker actifs :**
```powershell
docker ps --filter "name=bdqm"
```

**2. Backend accessible :**
```powershell
curl http://localhost:8080/actuator/health
```

**3. Frontend accessible :**
```
http://localhost:5174
```

**4. Connexion test :**
```
Email: admin@bsic.ci
Password: admin123
```

---

## 🔄 Changer d'Option

Vous pouvez changer d'option à tout moment :

```powershell
# Arrêter tous les services Docker
cd backend-java
docker-compose -f src/main/docker/services.yml down
cd ..

# Puis lancer le nouveau script
.\start-mysql-local.ps1          # Option 1
.\start-application.ps1          # Option 2 (admin requis)
.\start-with-port-3307.ps1       # Option 3
```

---

## 📚 Documentation Détaillée

| Option | Documentation |
|--------|---------------|
| **MySQL Local** | `MYSQL_LOCAL_SETUP.md` |
| **Docker MySQL** | `SOLUTION_IMMEDIATE.md` |
| **Port 3307** | `SOLUTION_IMMEDIATE.md` (section B) |
| **Général** | `DEMARRAGE_RAPIDE_FINAL.md` |

---

## 💡 Mon Conseil

**Pour vous :** Option 1 (MySQL Local)

**Raisons :**
1. Vous avez déjà MySQL local installé
2. Pas besoin de droits admin
3. Pas de conflit de port
4. Données persistantes
5. Setup le plus simple

**Commande :**
```powershell
.\start-mysql-local.ps1
```

**C'est parti !** 🚀

---

## 🆘 Aide Rapide

**Problème : MySQL local non accessible**
```powershell
Get-Service -Name MySQL80
Start-Service -Name MySQL80
mysql -u root -p
```

**Problème : Port 8080 occupé**
```powershell
Get-NetTCPConnection -LocalPort 8080
# Arrêter l'application qui utilise le port
```

**Problème : Docker ne démarre pas**
```powershell
docker ps -a
docker-compose down
docker system prune -f
```

---

**Choisissez votre option et démarrez !** ⚡
