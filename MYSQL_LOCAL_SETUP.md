# 🎯 Configuration MySQL LOCAL

## Vue d'ensemble

Cette configuration utilise **votre MySQL local** (port 3306) au lieu de Docker MySQL.

Docker lance uniquement :
- ✅ Keycloak (port 9083)
- ✅ Redis (port 6379)
- ❌ MySQL (utilise votre installation locale)

---

## 🚀 Démarrage Rapide

### Une seule commande :

```powershell
.\start-mysql-local.ps1
```

Ce script va :
1. ✅ Vérifier que MySQL local fonctionne
2. ✅ Arrêter le conteneur MySQL Docker (s'il existe)
3. ✅ Démarrer Keycloak et Redis (Docker)
4. ✅ Créer la base de données `bdqm` (si nécessaire)
5. ✅ Proposer de lancer le backend et frontend

---

## 📋 Prérequis MySQL Local

### 1. MySQL doit être installé et démarré

**Vérifier le service :**
```powershell
Get-Service -Name MySQL80
```

**Résultat attendu :** Status = `Running`

**Si arrêté, démarrer :**
```powershell
Start-Service -Name MySQL80
```

### 2. Configuration MySQL

**Credentials requis :**
- User: `root`
- Password: `bdqm`
- Database: `bdqm` (créée automatiquement)

**Si votre mot de passe root est différent :**

Modifiez `.env.mysql-local` :
```env
DB_USER=root
DB_PASSWORD=votre_mot_de_passe
```

### 3. Tester la connexion

```powershell
mysql -u root -pbdqm -e "SELECT 1"
```

**Si erreur "Access denied" :**

Option A - Changer le mot de passe MySQL :
```sql
ALTER USER 'root'@'localhost' IDENTIFIED BY 'bdqm';
FLUSH PRIVILEGES;
```

Option B - Modifier la config :
Éditez `.env.mysql-local` avec votre mot de passe actuel

---

## 🔧 Configuration

### Structure des fichiers

```
.env.mysql-local                    # Variables d'environnement
backend-java/src/main/docker/
  └─ services-sans-mysql.yml        # Docker sans MySQL
backend-java/src/main/resources/
  └─ application-local.yml          # Config Spring Boot
```

### Variables d'environnement

**`.env` (configuré automatiquement) :**
```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=bdqm
DB_NAME=bdqm
```

### Profil Spring Boot

Le backend utilise le profil `local` :
```yaml
spring:
  datasource:
    primary:
      jdbc-url: jdbc:mysql://localhost:3306/bdqm
      username: root
      password: bdqm
```

---

## 📊 Architecture

```
┌─────────────────────────────────────────┐
│         Frontend React                  │
│         localhost:5174                  │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│    Backend Spring Boot                  │
│    localhost:8080                       │
└──┬────────────┬─────────────────────────┘
   │            │
   ▼            ▼
┌─────────┐  ┌──────────────────────┐
│ MySQL   │  │ Docker Services      │
│ LOCAL   │  │ • Keycloak (9083)    │
│ 3306    │  │ • Redis (6379)       │
└─────────┘  └──────────────────────┘
```

---

## 🎬 Démarrage Complet

### Méthode 1 : Script Automatique (Recommandé)

```powershell
.\start-mysql-local.ps1
```

Puis répondez `o` pour démarrer automatiquement.

### Méthode 2 : Manuelle

**1. Services Docker :**
```powershell
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml up -d
cd ..
```

**2. Créer la base de données :**
```powershell
mysql -u root -pbdqm -e "CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

**3. Backend (terminal 1) :**
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=local"
```

**4. Frontend (terminal 2) :**
```powershell
npm run dev
```

**5. Navigateur :**
```
http://localhost:5174
```

---

## ✅ Vérifications

### Vérifier MySQL local

```powershell
# Service Windows
Get-Service -Name MySQL80

# Connexion
mysql -u root -pbdqm -e "SHOW DATABASES;"

# Base bdqm
mysql -u root -pbdqm bdqm -e "SHOW TABLES;"
```

### Vérifier Docker

```powershell
# Conteneurs actifs (pas de MySQL)
docker ps --filter "name=bdqm"

# Keycloak
curl http://localhost:9083

# Redis
docker exec bdqm-redis-1 redis-cli ping
```

### Vérifier Backend

```powershell
# Health check
curl http://localhost:8080/actuator/health

# API
curl http://localhost:8080/api/anomalies
```

---

## 🔄 Commandes Utiles

### Arrêter les services Docker

```powershell
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml down
```

### Réinitialiser la base de données

```powershell
mysql -u root -pbdqm -e "DROP DATABASE IF EXISTS bdqm; CREATE DATABASE bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

### Logs Docker

```powershell
# Keycloak
docker logs bdqm-keycloak-1 -f

# Redis
docker logs bdqm-redis-1 -f
```

### Voir les tables

```powershell
mysql -u root -pbdqm bdqm -e "SHOW TABLES;"
```

---

## 🆘 Dépannage

### Erreur : "Access denied for user 'root'@'localhost'"

**Solution 1 - Changer le mot de passe MySQL :**
```sql
mysql -u root -p
ALTER USER 'root'@'localhost' IDENTIFIED BY 'bdqm';
FLUSH PRIVILEGES;
EXIT;
```

**Solution 2 - Utiliser votre mot de passe actuel :**

Modifiez `.env.mysql-local` :
```env
DB_PASSWORD=votre_mot_de_passe_actuel
```

Puis modifiez `backend-java/src/main/resources/application-local.yml` :
```yaml
spring:
  datasource:
    primary:
      password: votre_mot_de_passe_actuel
```

### Erreur : "Unknown database 'bdqm'"

```powershell
mysql -u root -pbdqm -e "CREATE DATABASE bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

### Port 9083 déjà utilisé

```powershell
# Trouver le processus
Get-NetTCPConnection -LocalPort 9083

# Arrêter Keycloak
docker stop bdqm-keycloak-1
docker start bdqm-keycloak-1
```

### Backend ne démarre pas

**Vérifier les logs :**
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=local"
```

**Erreurs communes :**
- MySQL non accessible → Vérifier service et credentials
- Port 8080 occupé → Arrêter autre application
- Keycloak non prêt → Attendre 30 secondes

---

## 📊 Comparaison des Configurations

| Aspect | MySQL Docker | MySQL Local |
|--------|--------------|-------------|
| Installation | Automatique | Manuelle (déjà installé) |
| Port | 3306 (peut conflit) | 3306 (natif) |
| Données | Éphémères | Persistantes |
| Performance | Légèrement plus lent | Natif (plus rapide) |
| Configuration | docker-compose | my.ini / my.cnf |

---

## 💡 Avantages MySQL Local

✅ **Pas de conflit de port** - MySQL local reste sur son port natif  
✅ **Données persistantes** - Pas de perte lors des redémarrages Docker  
✅ **Performance native** - Pas de virtualisation  
✅ **Outils existants** - MySQL Workbench, phpMyAdmin, etc.  
✅ **Simplicité** - Une base de données pour tous vos projets  

---

## 🎯 Connexion avec MySQL Workbench

**Configuration :**
```
Host: localhost
Port: 3306
User: root
Password: bdqm
Database: bdqm
```

**URL de connexion :**
```
mysql://root:bdqm@localhost:3306/bdqm
```

---

## 🔐 Utilisateurs de Test

Une fois l'application démarrée :

```
Email:    admin@bsic.ci
Password: admin123
Role:     Administrator

Email:    auditor@bsic.ci
Password: auditor123
Role:     Auditor
```

---

## 📚 Documentation Associée

- `DEMARRAGE_RAPIDE_FINAL.md` - Guide général
- `SOLUTION_IMMEDIATE.md` - Résolution conflits port
- `STATUS_CORRECTION.md` - État du projet
- `ARCHITECTURE_ET_DEPANNAGE.md` - Architecture détaillée

---

## ✨ Commande Magique

**Tout en une ligne :**

```powershell
.\start-mysql-local.ps1
```

**C'est tout !** 🎉

---

**Votre MySQL local est maintenant intégré à l'application BDQM !** 🚀
