# ✨ Utiliser MySQL Local - Guide Express

## 🎯 Vous Voulez Utiliser Votre MySQL Local

**Parfait ! Voici comment faire en 1 minute.**

---

## ⚡ Démarrage Ultra-Rapide

### Une seule commande :

```powershell
.\start-mysql-local.ps1
```

**Tapez `o` quand on vous le demande.**

**Attendez 30 secondes.**

**Ouvrez : http://localhost:5174**

**C'EST TOUT !** ✅

---

## 📋 Ce Qui Va Se Passer

Le script va :

1. ✅ Vérifier que MySQL local fonctionne
2. ✅ Arrêter le conteneur MySQL Docker (s'il existe)
3. ✅ Démarrer uniquement Keycloak et Redis
4. ✅ Créer la base `bdqm` dans votre MySQL local
5. ✅ Lancer le backend et frontend automatiquement

---

## 🔧 Configuration MySQL Local Requise

**Credentials par défaut :**
```
User:     root
Password: bdqm
Database: bdqm (créée automatiquement)
Port:     3306
```

**Si votre mot de passe root est différent :**

1. Éditez `.env.mysql-local`
2. Changez `DB_PASSWORD=bdqm` par votre mot de passe
3. Relancez le script

---

## ✅ Vérification Rapide

### MySQL local fonctionne ?

```powershell
Get-Service -Name MySQL80
```

**Résultat attendu :** Status = `Running`

**Si arrêté :**
```powershell
Start-Service -Name MySQL80
```

### Tester connexion :

```powershell
mysql -u root -pbdqm -e "SELECT 1"
```

**Si erreur "Access denied" :**

Changez le mot de passe MySQL :
```sql
mysql -u root -p
ALTER USER 'root'@'localhost' IDENTIFIED BY 'bdqm';
FLUSH PRIVILEGES;
EXIT;
```

---

## 🎬 Étapes Détaillées (Optionnel)

Si vous préférez comprendre :

### 1. Arrêter Docker MySQL

```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml down
cd ..
```

### 2. Démarrer Services (sans MySQL)

```powershell
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml up -d
cd ..
```

### 3. Créer Base de Données

```powershell
mysql -u root -pbdqm -e "CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
```

### 4. Backend (Terminal 1)

```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=local"
```

### 5. Frontend (Terminal 2)

```powershell
npm run dev
```

---

## 🏗️ Architecture

```
Frontend (5174)
       ↓
Backend Spring Boot (8080)
       ↓
   ┌───┴────────────┐
   ↓                ↓
MySQL LOCAL    Docker Services
  (3306)       • Keycloak (9083)
               • Redis (6379)
```

**Docker ne lance PAS MySQL !**  
Votre MySQL local est utilisé directement.

---

## 📊 Avantages de Cette Configuration

✅ **Pas de conflit de port** - Votre MySQL reste sur 3306  
✅ **Pas de droits admin requis** - Pas besoin d'arrêter de service  
✅ **Données persistantes** - Pas de perte au redémarrage  
✅ **Performance native** - Pas de virtualisation  
✅ **Outils familiers** - MySQL Workbench, etc.  

---

## 🎯 Connexion à l'Application

Une fois démarré :

**URL :** http://localhost:5174

**Credentials Admin :**
```
Email:    admin@bsic.ci
Password: admin123
```

**Credentials Auditeur :**
```
Email:    auditor@bsic.ci
Password: auditor123
```

---

## 🔍 Commandes Utiles

### Voir les tables créées

```powershell
mysql -u root -pbdqm bdqm -e "SHOW TABLES;"
```

### Vérifier les services Docker

```powershell
docker ps --filter "name=bdqm"
```

**Résultat attendu :** 2 conteneurs (Keycloak + Redis)

### Arrêter tout

```powershell
# Arrêter Docker
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml down

# Arrêter backend et frontend (Ctrl+C dans leurs terminaux)
```

---

## 🆘 Dépannage Express

### Erreur : "Access denied"

Votre mot de passe MySQL est différent.

**Solution :**
```powershell
# Éditez .env.mysql-local
notepad .env.mysql-local

# Changez la ligne:
DB_PASSWORD=votre_mot_de_passe_actuel
```

### Erreur : "Service MySQL80 introuvable"

MySQL n'est pas installé ou le service a un autre nom.

**Vérifier :**
```powershell
Get-Service | Where-Object { $_.Name -like '*mysql*' }
```

### Backend ne démarre pas

**Vérifier MySQL local :**
```powershell
Get-Service -Name MySQL80
mysql -u root -pbdqm -e "SHOW DATABASES;"
```

**Vérifier Keycloak :**
```powershell
curl http://localhost:9083
```

---

## 📚 Documentation Complète

**Guide détaillé :** `MYSQL_LOCAL_SETUP.md`

**Autres options MySQL :** `CHOISIR_CONFIG_MYSQL.md`

**Comparaison des solutions :** `SOLUTION_IMMEDIATE.md`

---

## ✨ Récapitulatif

**Votre besoin :**  
Utiliser MySQL local au lieu de Docker MySQL

**La solution :**  
```powershell
.\start-mysql-local.ps1
```

**Configuration :**
- Docker : Keycloak + Redis seulement
- MySQL : Votre installation locale (port 3306)
- Base : `bdqm` (créée automatiquement)

**Credentials MySQL :**
- User: `root`
- Password: `bdqm`

**Application :**
- Frontend: http://localhost:5174
- Backend: http://localhost:8080
- Login: admin@bsic.ci / admin123

---

**C'est parti !** 🚀

```powershell
.\start-mysql-local.ps1
```
