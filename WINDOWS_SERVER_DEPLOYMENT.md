# Guide de Déploiement sur Windows Server 2016

## Prérequis Windows Server 2016

### 1. Installer Node.js
- Télécharger Node.js 18.x LTS depuis https://nodejs.org
- Installer avec les options par défaut
- Vérifier l'installation: `node --version` et `npm --version`

### 2. Installer Java JDK 17
- Télécharger OpenJDK 17 depuis https://adoptium.net/
- Installer et configurer JAVA_HOME dans les variables d'environnement système
- Ajouter %JAVA_HOME%\bin au PATH
- Vérifier: `java -version`

### 3. Installer Maven
- Télécharger Apache Maven depuis https://maven.apache.org/download.cgi
- Extraire dans C:\Program Files\Apache\maven
- Ajouter C:\Program Files\Apache\maven\bin au PATH
- Vérifier: `mvn -version`

### 4. Installer MySQL 8.0
- Télécharger MySQL Community Server 8.0 depuis https://dev.mysql.com/downloads/mysql/
- Installer comme service Windows
- Configurer le mot de passe root
- Démarrer le service MySQL

### 5. Installer Git (optionnel)
- Télécharger depuis https://git-scm.com/download/win
- Installer avec les options par défaut

## Configuration de la Base de Données

### Étape 1: Créer la base de données

```cmd
mysql -u root -p
```

```sql
CREATE DATABASE IF NOT EXISTS bdqm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'bdqm'@'localhost' IDENTIFIED BY 'bdqm';
GRANT ALL PRIVILEGES ON bdqm.* TO 'bdqm'@'localhost';
CREATE DATABASE IF NOT EXISTS keycloak CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
GRANT ALL PRIVILEGES ON keycloak.* TO 'bdqm'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### Étape 2: Importer les données

```cmd
cd C:\chemin\vers\projet
mysql -u bdqm -p bdqm < database\bank_data_quality_full.sql
```

## Installation de l'Application

### Étape 1: Copier les fichiers du projet

Copiez l'ensemble du projet dans `C:\BSIC\bank-data-quality-monitor`

### Étape 2: Configuration des variables d'environnement

Créez un fichier `.env` à la racine du projet:

```env
# Configuration MySQL
DB_HOST=localhost
DB_PORT=3306
DB_USER=bdqm
DB_PASSWORD=bdqm
DB_NAME=bdqm

# Configuration Keycloak
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
KEYCLOAK_REALM=bsic-bank
KEYCLOAK_CLIENT_ID=bdqm-backend
KEYCLOAK_ADMIN_CLIENT_ID=bdqm-backend
KEYCLOAK_ADMIN_CLIENT_SECRET=mM84Od4Uy10A0HImckJq4ARj29SLOPvp

# JWT Configuration
JWT_SECRET=bank_data_quality_secret_key_2024_change_in_production
JWT_EXPIRES_IN=24h

# API Configuration
VITE_API_BASE_URL=http://localhost:8080/api

# CORS Origins
CORS_ORIGINS=http://localhost:5173,http://localhost:5174,http://localhost:3000,http://localhost:9083
```

### Étape 3: Installation des dépendances

```cmd
cd C:\BSIC\bank-data-quality-monitor

rem Installer les dépendances Node.js
npm install

rem Compiler le backend Java
cd backend-java
mvn clean install -DskipTests
cd ..
```

### Étape 4: Build du frontend

```cmd
npm run build
```

## Démarrage des Services

### Option 1: Démarrage Manuel (Développement)

Ouvrir 3 fenêtres PowerShell/CMD:

**Terminal 1: Backend Java (Spring Boot)**
```cmd
cd C:\BSIC\bank-data-quality-monitor\backend-java
mvn spring-boot:run
```

**Terminal 2: Frontend (Vite)**
```cmd
cd C:\BSIC\bank-data-quality-monitor
npm run dev
```

L'application sera accessible sur:
- Frontend: http://localhost:5174
- Backend API: http://localhost:8080
- Keycloak: http://localhost:9083

### Option 2: Démarrage avec IIS (Production)

#### Configuration IIS

1. **Installer IIS et modules nécessaires**
   - Ouvrir "Server Manager"
   - Ajouter rôles et fonctionnalités
   - Cocher "Web Server (IIS)"
   - Installer "URL Rewrite Module" et "Application Request Routing"

2. **Installer IISNode**
   - Télécharger depuis https://github.com/Azure/iisnode
   - Installer sur le serveur

3. **Créer le site dans IIS**
   - Ouvrir IIS Manager
   - Ajouter un nouveau site
   - Nom: BSIC Bank Data Quality
   - Physical path: C:\BSIC\bank-data-quality-monitor\dist
   - Binding: Port 80 ou 443

4. **Configurer le web.config**

Créer `C:\BSIC\bank-data-quality-monitor\dist\web.config`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <system.webServer>
    <rewrite>
      <rules>
        <rule name="React Routes" stopProcessing="true">
          <match url=".*" />
          <conditions logicalGrouping="MatchAll">
            <add input="{REQUEST_FILENAME}" matchType="IsFile" negate="true" />
            <add input="{REQUEST_FILENAME}" matchType="IsDirectory" negate="true" />
            <add input="{REQUEST_URI}" pattern="^/(api)" negate="true" />
          </conditions>
          <action type="Rewrite" url="/" />
        </rule>
        <rule name="API Proxy" stopProcessing="true">
          <match url="^api/(.*)" />
          <action type="Rewrite" url="http://localhost:8080/api/{R:1}" />
        </rule>
      </rules>
    </rewrite>
    <staticContent>
      <mimeMap fileExtension=".json" mimeType="application/json" />
      <mimeMap fileExtension=".woff" mimeType="application/font-woff" />
      <mimeMap fileExtension=".woff2" mimeType="application/font-woff2" />
    </staticContent>
  </system.webServer>
</configuration>
```

### Créer des Services Windows pour le Backend

#### 1. Installer NSSM (Non-Sucking Service Manager)

```cmd
rem Télécharger NSSM depuis https://nssm.cc/download
rem Extraire dans C:\BSIC\nssm
```

#### 2. Créer le service Backend Java

```cmd
cd C:\BSIC\nssm\win64

rem Créer le service
nssm install BSICBackendJava "C:\Program Files\Java\jdk-17\bin\java.exe"
nssm set BSICBackendJava AppParameters "-jar C:\BSIC\bank-data-quality-monitor\backend-java\target\data-quality-backend-0.0.1-SNAPSHOT.jar"
nssm set BSICBackendJava AppDirectory "C:\BSIC\bank-data-quality-monitor\backend-java"
nssm set BSICBackendJava DisplayName "BSIC Backend Java"
nssm set BSICBackendJava Description "BSIC Bank Data Quality Backend Service"
nssm set BSICBackendJava Start SERVICE_AUTO_START

rem Démarrer le service
nssm start BSICBackendJava
```

#### 3. Vérifier les services

```cmd
rem Vérifier le statut
nssm status BSICBackendJava

rem Voir les logs
nssm rotate BSICBackendJava
```

## Sécurité et Optimisation

### 1. Configurer le Pare-feu Windows

```cmd
rem Ouvrir les ports nécessaires
netsh advfirewall firewall add rule name="BSIC HTTP" dir=in action=allow protocol=TCP localport=80
netsh advfirewall firewall add rule name="BSIC HTTPS" dir=in action=allow protocol=TCP localport=443
netsh advfirewall firewall add rule name="BSIC Backend" dir=in action=allow protocol=TCP localport=8080
```

### 2. Configurer SSL/TLS

- Obtenir un certificat SSL (Let's Encrypt, DigiCert, etc.)
- Installer le certificat dans IIS
- Configurer le binding HTTPS sur le port 443

### 3. Optimiser MySQL

Éditer `C:\ProgramData\MySQL\MySQL Server 8.0\my.ini`:

```ini
[mysqld]
max_connections = 200
innodb_buffer_pool_size = 2G
innodb_log_file_size = 512M
query_cache_type = 1
query_cache_size = 64M
```

Redémarrer le service MySQL:
```cmd
net stop MySQL80
net start MySQL80
```

## Maintenance et Monitoring

### 1. Backups Automatiques

Créer un script `C:\BSIC\scripts\backup.bat`:

```batch
@echo off
SET BACKUP_DIR=C:\BSIC\backups
SET DATE=%date:~-4%%date:~3,2%%date:~0,2%
SET TIME=%time:~0,2%%time:~3,2%

rem Créer le répertoire de backup si nécessaire
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

rem Backup MySQL
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump" -u bdqm -pbdqm bdqm > "%BACKUP_DIR%\bdqm_%DATE%_%TIME%.sql"

rem Supprimer les backups de plus de 30 jours
forfiles /p "%BACKUP_DIR%" /s /m *.sql /d -30 /c "cmd /c del @path"

echo Backup completed at %DATE% %TIME%
```

Planifier avec le Planificateur de tâches Windows:
- Ouvrir "Task Scheduler"
- Créer une nouvelle tâche
- Déclencheur: Quotidien à 2h00
- Action: Démarrer un programme `C:\BSIC\scripts\backup.bat`

### 2. Monitoring des Logs

Les logs se trouvent dans:
- Backend Java: `C:\BSIC\bank-data-quality-monitor\backend-java\logs\`
- MySQL: `C:\ProgramData\MySQL\MySQL Server 8.0\Data\`
- IIS: `C:\inetpub\logs\LogFiles\`

### 3. Monitoring des Performances

- Utiliser Grafana: http://localhost:3000 (admin/admin)
- Utiliser Prometheus: http://localhost:9090

## Utilisateurs par Défaut

| Rôle | Email | Mot de passe |
|------|-------|--------------|
| Administrateur | admin@bsic.ci | admin123 |
| Auditeur | auditor@bsic.ci | auditor123 |
| Agence AG001 | ag001@bsic.ci | ag001pass |

## Dépannage

### Problème: Le service backend ne démarre pas

1. Vérifier les logs: `C:\BSIC\bank-data-quality-monitor\backend-java\logs\application.log`
2. Vérifier que MySQL est démarré: `net start MySQL80`
3. Vérifier que Java est correctement installé: `java -version`
4. Vérifier les variables d'environnement

### Problème: Erreur de connexion à MySQL

1. Vérifier que MySQL est accessible:
```cmd
mysql -u bdqm -p -h localhost
```

2. Vérifier le fichier `.env`
3. Tester la connexion depuis Java

### Problème: Frontend ne charge pas

1. Vérifier que le build est complet: `npm run build`
2. Vérifier les permissions IIS sur le dossier `dist`
3. Vérifier les logs IIS
4. Vérifier le web.config

## Support

Pour toute question:
- Documentation technique: Voir les fichiers .md dans le projet
- Logs d'application: `C:\BSIC\bank-data-quality-monitor\backend-java\logs\`
- Email: support-tech@bsic.ci

---

**Version**: 2.0
**Date**: Janvier 2026
**Status**: Production Ready pour Windows Server 2016
