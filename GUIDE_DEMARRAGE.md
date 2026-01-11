# Guide de Démarrage - Moniteur Qualité des Données BSIC

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir :

- ✅ **Node.js** version 18 ou supérieure
- ✅ **Java JDK** version 17 ou supérieure
- ✅ **Maven** version 3.6 ou supérieure
- ✅ **MySQL** version 8.0 ou supérieure (ou accès à un serveur MySQL)
- ✅ **Informix** - Accès à la base de données (IP: 10.3.0.66, Port: 1526)
- ✅ **Git** pour cloner le projet

## 🚀 Installation Étape par Étape

### Étape 1 : Vérifier les prérequis

Ouvrez un terminal et vérifiez vos versions :

```bash
# Vérifier Node.js
node --version
# Doit afficher : v18.x.x ou supérieur

# Vérifier Java
java -version
# Doit afficher : java version "17" ou supérieur

# Vérifier Maven
mvn -version
# Doit afficher : Apache Maven 3.6.x ou supérieur

# Vérifier MySQL
mysql --version
# Doit afficher : mysql Ver 8.0.x
```

### Étape 2 : Naviguer dans le répertoire du projet

```bash
cd /chemin/vers/votre/projet
```

### Étape 3 : Configuration des variables d'environnement

#### A. Frontend - Fichier `.env`

Le fichier `.env` existe déjà à la racine du projet. Vérifiez qu'il contient :

```env
# Configuration Backend Java (Port 8080)
VITE_API_BASE_URL=http://localhost:8080

# Configuration MySQL
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=Bamako@2209
DB_NAME=bank_data_quality

# Configuration Supabase (optionnel)
VITE_SUPABASE_URL=https://etvrnjuzerotpmngcpty.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# JWT Configuration
JWT_SECRET=bank_data_quality_secret_key_2024_change_in_production
JWT_EXPIRES_IN=24h
```

#### B. Backend Java - Fichier `application.yml`

Vérifiez le fichier `backend-java/src/main/resources/application.yml` :

```yaml
spring:
  datasource:
    # MySQL principal
    url: jdbc:mysql://localhost:3306/bank_data_quality
    username: root
    password: Bamako@2209

    # Informix (source des données)
    informix:
      url: jdbc:informix-sqli://10.3.0.66:1526/bdmsa:INFORMIXSERVER=ol_bdmsa
      username: bank
      password: bank

server:
  port: 8080
```

### Étape 4 : Installation des dépendances

#### A. Installer les dépendances Frontend

```bash
npm install
```

Cette commande va installer tous les packages nécessaires (React, Vite, Tailwind, etc.)

#### B. Installer les dépendances Backend Java

```bash
cd backend-java
mvn clean install -DskipTests
cd ..
```

### Étape 5 : Initialiser la base de données MySQL

#### Option A : Avec les scripts fournis

```bash
# Créer les tables MySQL
npm run setup:mysql

# Insérer les données initiales (utilisateurs, agences, etc.)
npm run seed:mysql
```

#### Option B : Manuellement avec MySQL

```bash
# Se connecter à MySQL
mysql -u root -p

# Créer la base de données
CREATE DATABASE IF NOT EXISTS bank_data_quality;
USE bank_data_quality;

# Exécuter le script de création des tables
SOURCE database/mysql-schema.sql;

# Quitter MySQL
EXIT;
```

### Étape 6 : Démarrage de l'application

Vous avez deux options pour démarrer l'application :

#### Option A : Démarrage automatique avec le script PowerShell (Windows)

```powershell
.\start-application.ps1
```

Ce script va :
1. Démarrer le backend Java sur le port 8080
2. Démarrer le frontend React sur le port 5174
3. Ouvrir automatiquement votre navigateur

#### Option B : Démarrage manuel (Windows/Linux/Mac)

**Terminal 1 - Backend Java :**
```bash
cd backend-java
mvn spring-boot:run
```

Attendez de voir :
```
Started DataQualityBackendApplication in X.XXX seconds
Informix DataSource initialized successfully
```

**Terminal 2 - Frontend React :**
```bash
npm run dev
```

Attendez de voir :
```
VITE v5.4.19  ready in XXX ms

➜  Local:   http://localhost:5174/
➜  Network: http://192.168.x.x:5174/
```

### Étape 7 : Accéder à l'application

Ouvrez votre navigateur et accédez à :

```
http://localhost:5174
```

Vous devriez voir la page de connexion du Moniteur de Qualité des Données BSIC.

## 👤 Comptes de test par défaut

### 1. Administrateur
- **Nom d'utilisateur :** `admin`
- **Mot de passe :** `admin123`
- **Rôle :** Administrateur système
- **Accès :** Toutes les fonctionnalités

### 2. Auditeur
- **Nom d'utilisateur :** `auditor`
- **Mot de passe :** `auditor123`
- **Rôle :** Auditeur
- **Accès :** Consultation et validation

### 3. Utilisateur Agence 001
- **Nom d'utilisateur :** `AG001`
- **Mot de passe :** `agency123`
- **Rôle :** Utilisateur d'agence
- **Accès :** Anomalies de son agence uniquement

### 4. Utilisateur Agence 002
- **Nom d'utilisateur :** `AG002`
- **Mot de passe :** `agency123`
- **Rôle :** Utilisateur d'agence
- **Accès :** Anomalies de son agence uniquement

## 🔍 Vérification de l'installation

### 1. Vérifier le Backend Java

Ouvrez votre navigateur et testez :

```
http://localhost:8080/api/health
```

Vous devriez recevoir :
```json
{
  "status": "UP",
  "database": "Connected"
}
```

### 2. Vérifier la connexion Informix

Dans les logs du backend, vous devriez voir :
```
Informix DataSource initialized successfully
Connected to Informix database: bdmsa
```

### 3. Vérifier le Frontend

```
http://localhost:5174
```

Vous devriez voir la page de connexion avec le logo BSIC.

## ❌ Résolution des problèmes courants

### Problème 1 : "Port 8080 already in use"

**Solution :**
```bash
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :8080
kill -9 <PID>
```

Ou changez le port dans `application.yml` :
```yaml
server:
  port: 8081
```
Et dans `.env` :
```env
VITE_API_BASE_URL=http://localhost:8081
```

### Problème 2 : "Cannot connect to MySQL"

**Vérifications :**
1. MySQL est-il démarré ?
   ```bash
   # Windows
   net start MySQL80

   # Linux
   sudo systemctl start mysql
   ```

2. Le mot de passe est-il correct ?
   ```bash
   mysql -u root -p
   # Entrez le mot de passe
   ```

3. La base de données existe-t-elle ?
   ```sql
   SHOW DATABASES;
   ```

### Problème 3 : "Cannot connect to Informix"

**Vérifications :**
1. Le serveur Informix est-il accessible ?
   ```bash
   ping 10.3.0.66
   ```

2. Le port 1526 est-il ouvert ?
   ```bash
   telnet 10.3.0.66 1526
   ```

3. Les credentials sont-ils corrects ?
   - Vérifiez `INFORMIX_USER` et `INFORMIX_PASSWORD` dans `application.yml`

### Problème 4 : "401 Unauthorized" dans le navigateur

**Cause :** Vous n'êtes pas connecté

**Solution :**
1. Allez sur http://localhost:5174/login
2. Connectez-vous avec un des comptes ci-dessus
3. Le token JWT sera automatiquement stocké

### Problème 5 : Les données n'apparaissent pas

**Vérifications :**
1. Le backend Java est-il démarré ?
2. Êtes-vous connecté avec un compte valide ?
3. Ouvrez la console développeur (F12) et vérifiez les erreurs
4. Vérifiez les logs du backend Java

### Problème 6 : "Module not found" lors du npm install

**Solution :**
```bash
# Supprimer node_modules et package-lock.json
rm -rf node_modules package-lock.json

# Nettoyer le cache npm
npm cache clean --force

# Réinstaller
npm install
```

## 🔧 Configuration avancée

### Activer Informix (si commenté)

Dans le fichier `.env`, décommentez :
```env
INFORMIX_HOST=10.3.0.66
INFORMIX_PORT=1526
INFORMIX_SERVER=ol_bdmsa
INFORMIX_DATABASE=bdmsa
INFORMIX_USER=bank
INFORMIX_PASSWORD=bank
```

### Configurer LDAP (optionnel)

Dans `application.yml` :
```yaml
spring:
  ldap:
    urls: ldap://your-ldap-server:389
    base: dc=bsic,dc=local
    username: cn=admin,dc=bsic,dc=local
    password: your-ldap-password
```

### Configurer Redis pour le cache (optionnel)

Dans `application.yml` :
```yaml
spring:
  redis:
    host: localhost
    port: 6379
    password: your-redis-password
```

## 📊 Monitoring

### Logs Backend Java
Les logs sont disponibles dans :
```
backend-java/logs/application.log
```

### Logs Frontend
Ouvrez la console développeur (F12) dans le navigateur

### Métriques Prometheus (optionnel)
Si configuré, accédez à :
```
http://localhost:8080/actuator/metrics
```

## 🛑 Arrêt de l'application

### Arrêt manuel
1. **Backend Java :** Appuyez sur `Ctrl+C` dans le terminal du backend
2. **Frontend React :** Appuyez sur `Ctrl+C` dans le terminal du frontend

### Arrêt avec le script PowerShell
```powershell
# Le script nettoie automatiquement les processus à la fermeture
# Ou fermez simplement les fenêtres de terminal
```

## 📚 Prochaines étapes

Maintenant que votre application est démarrée, consultez le **GUIDE_TESTS.md** pour apprendre à utiliser toutes les fonctionnalités avec des cas pratiques.

## 🆘 Support

En cas de problème :
1. Vérifiez les logs du backend Java
2. Vérifiez la console développeur du navigateur (F12)
3. Assurez-vous que tous les services (MySQL, Informix) sont accessibles
4. Vérifiez que les ports 8080 et 5174 sont disponibles

## 📝 Checklist de vérification

- [ ] Node.js installé et version correcte
- [ ] Java JDK installé et version correcte
- [ ] Maven installé
- [ ] MySQL installé et démarré
- [ ] Base de données MySQL créée
- [ ] Tables MySQL créées (script setup:mysql)
- [ ] Données initiales insérées (script seed:mysql)
- [ ] Fichier .env configuré
- [ ] Fichier application.yml configuré
- [ ] Backend Java démarré sur port 8080
- [ ] Frontend React démarré sur port 5174
- [ ] Connexion réussie avec un compte test
- [ ] Données affichées dans le dashboard

**Félicitations ! Votre application est maintenant opérationnelle.**
