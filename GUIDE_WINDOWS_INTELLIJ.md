# Guide d'Installation - Windows 11 + IntelliJ IDEA

Guide complet pour exporter et exécuter le projet BSIC Data Quality sur Windows 11 avec IntelliJ IDEA.

## Table des Matières

1. [Prérequis](#prérequis)
2. [Installation des Outils](#installation-des-outils)
3. [Export du Projet](#export-du-projet)
4. [Configuration IntelliJ IDEA](#configuration-intellij-idea)
5. [Démarrage avec Docker](#démarrage-avec-docker)
6. [Développement](#développement)
7. [Dépannage](#dépannage)

---

## Prérequis

### Système Requis

- **OS**: Windows 11 (64-bit)
- **RAM**: 16 GB minimum (recommandé)
- **Disque**: 30 GB d'espace libre
- **Processeur**: 4 cœurs minimum

### Logiciels Nécessaires

1. **Docker Desktop** pour Windows
2. **Git** pour Windows
3. **IntelliJ IDEA** (Community ou Ultimate)
4. **Java JDK 17** (inclus avec IntelliJ)
5. **Node.js 20** LTS

---

## Installation des Outils

### 1. Installer Docker Desktop

1. **Télécharger Docker Desktop**
   - Aller sur: https://www.docker.com/products/docker-desktop/
   - Télécharger "Docker Desktop for Windows"

2. **Installer**
   - Exécuter le fichier `Docker Desktop Installer.exe`
   - Cocher "Use WSL 2 instead of Hyper-V"
   - Suivre l'assistant d'installation
   - Redémarrer si demandé

3. **Vérifier l'installation**
   - Ouvrir PowerShell
   ```powershell
   docker --version
   docker-compose --version
   ```

4. **Configuration Docker Desktop**
   - Ouvrir Docker Desktop
   - Aller dans Settings → Resources
   - Allouer au moins:
     - **CPUs**: 4
     - **Memory**: 8 GB
     - **Disk**: 50 GB
   - Cliquer "Apply & Restart"

### 2. Installer Git

1. **Télécharger Git**
   - Aller sur: https://git-scm.com/download/win
   - Télécharger la dernière version

2. **Installer**
   - Exécuter le fichier téléchargé
   - Options recommandées:
     - Editor: VS Code ou Notepad++
     - PATH: "Git from the command line and also from 3rd-party software"
     - HTTPS: "Use the OpenSSL library"
     - Line endings: "Checkout Windows-style, commit Unix-style"

3. **Vérifier**
   ```powershell
   git --version
   ```

### 3. Installer IntelliJ IDEA

1. **Télécharger IntelliJ IDEA**
   - Community (gratuit): https://www.jetbrains.com/idea/download/?section=windows
   - Ultimate (payant, 30 jours d'essai): Mêmes fonctionnalités + Spring Boot support

2. **Installer**
   - Exécuter le fichier téléchargé
   - Cocher:
     - ✅ 64-bit launcher
     - ✅ Add "Open Folder as Project"
     - ✅ .java
     - ✅ Add launchers dir to PATH
   - Terminer l'installation

3. **Premier lancement**
   - Lancer IntelliJ IDEA
   - Configurer le thème (Darcula ou Light)
   - Installer les plugins suggérés

### 4. Installer Node.js

1. **Télécharger Node.js**
   - Aller sur: https://nodejs.org/
   - Télécharger la version LTS (20.x)

2. **Installer**
   - Exécuter le fichier MSI
   - Suivre l'assistant
   - Cocher "Automatically install the necessary tools"

3. **Vérifier**
   ```powershell
   node --version
   npm --version
   ```

---

## Export du Projet

### Méthode 1: Depuis Git (Recommandé)

Si votre projet est dans un repository Git:

```powershell
# Créer un dossier pour vos projets
New-Item -Path "C:\Projects" -ItemType Directory -Force
cd C:\Projects

# Cloner le projet
git clone <URL_DU_REPOSITORY> bsic-data-quality
cd bsic-data-quality
```

### Méthode 2: Depuis Archive ZIP

Si vous avez une archive du projet:

1. **Extraire l'archive**
   - Clic droit sur le ZIP
   - "Extraire tout..."
   - Choisir `C:\Projects\bsic-data-quality`

2. **Vérifier la structure**
   ```powershell
   cd C:\Projects\bsic-data-quality
   dir
   ```

   Vous devez voir:
   ```
   📁 backend-java/
   📁 src/
   📁 keycloak/
   📁 monitoring/
   📁 scripts/
   📄 docker-compose.yml
   📄 package.json
   📄 pom.xml (dans backend-java/)
   ```

---

## Configuration IntelliJ IDEA

### 1. Ouvrir le Projet

1. **Lancer IntelliJ IDEA**

2. **Ouvrir le projet**
   - File → Open
   - Naviguer vers `C:\Projects\bsic-data-quality`
   - Sélectionner le dossier
   - Cliquer "OK"

3. **IntelliJ va détecter**
   - Frontend: Projet Node.js/React
   - Backend: Projet Maven/Spring Boot

### 2. Configurer le Backend (Java)

1. **Ouvrir le module backend**
   - Dans Project Explorer, ouvrir `backend-java`
   - IntelliJ détecte automatiquement Maven

2. **Configurer le JDK**
   - File → Project Structure → Project
   - SDK: Sélectionner JDK 17
   - Si absent, cliquer "Download JDK..."
     - Vendor: Eclipse Temurin
     - Version: 17
     - Cliquer "Download"

3. **Importer les dépendances Maven**
   - Ouvrir `backend-java/pom.xml`
   - IntelliJ affiche un popup "Load Maven Changes"
   - Cliquer "Load Changes"
   - Attendre le téléchargement (5-10 min)

4. **Vérifier la compilation**
   - Build → Build Project
   - Vérifier qu'il n'y a pas d'erreurs

### 3. Configurer le Frontend (React)

1. **Configurer Node.js**
   - File → Settings → Languages & Frameworks → Node.js
   - Node interpreter: `C:\Program Files\nodejs\node.exe`
   - Package manager: npm

2. **Installer les dépendances**
   - Ouvrir le Terminal dans IntelliJ (Alt + F12)
   ```powershell
   npm install
   ```

3. **Installer les plugins IntelliJ (optionnel)**
   - File → Settings → Plugins
   - Rechercher et installer:
     - Docker
     - .env files support
     - GitToolBox

---

## Configuration du Projet

### 1. Créer le fichier .env

1. **Dans IntelliJ**
   - Clic droit sur `.env.example`
   - Copy
   - Clic droit à la racine du projet
   - Paste
   - Renommer en `.env`

2. **Ou en PowerShell**
   ```powershell
   cd C:\Projects\bsic-data-quality
   Copy-Item .env.example .env
   ```

3. **Modifier les variables (optionnel)**
   - Ouvrir `.env` dans IntelliJ
   - Les valeurs par défaut fonctionnent pour le développement

### 2. Rendre les scripts exécutables

Les scripts `.sh` ne s'exécutent pas directement sur Windows. Deux solutions:

#### Option A: Utiliser Git Bash (Recommandé)

1. **Ouvrir Git Bash**
   - Clic droit dans le dossier du projet
   - "Git Bash Here"

2. **Exécuter les scripts**
   ```bash
   ./docker-start.sh dev
   ```

#### Option B: Utiliser PowerShell

1. **Créer des scripts PowerShell**

   Créer `docker-start.ps1`:
   ```powershell
   # Fichier: docker-start.ps1
   param(
       [string]$env = "dev"
   )

   Write-Host "Starting BSIC Data Quality Platform in $env mode..." -ForegroundColor Blue

   # Vérifier .env
   if (-not (Test-Path .env)) {
       Copy-Item .env.example .env
       Write-Host ".env file created from .env.example" -ForegroundColor Green
   }

   # Démarrer les services
   if ($env -eq "dev") {
       docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
   } else {
       docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
   }

   Write-Host "Services started successfully!" -ForegroundColor Green
   Write-Host "Access URLs:" -ForegroundColor Blue
   Write-Host "  Frontend:    http://localhost" -ForegroundColor Green
   Write-Host "  Backend API: http://localhost:8080" -ForegroundColor Green
   Write-Host "  Keycloak:    http://localhost:8180" -ForegroundColor Green
   ```

2. **Autoriser l'exécution de scripts PowerShell**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

---

## Démarrage avec Docker

### 1. Démarrer Docker Desktop

1. **Lancer Docker Desktop**
   - Chercher "Docker Desktop" dans le menu Démarrer
   - Attendre que Docker soit "running" (icône verte)

2. **Vérifier que Docker est prêt**
   ```powershell
   docker ps
   ```

### 2. Démarrer les services

#### Avec Git Bash:
```bash
cd /c/Projects/bsic-data-quality
./docker-start.sh dev
```

#### Avec PowerShell:
```powershell
cd C:\Projects\bsic-data-quality
.\docker-start.ps1 dev
```

#### Avec Docker Compose directement:
```powershell
docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
```

### 3. Attendre le démarrage

Le premier démarrage prend 5-10 minutes car Docker doit:
- Télécharger les images (MySQL, Redis, etc.)
- Builder le frontend
- Builder le backend
- Initialiser les bases de données

**Suivre les logs:**
```powershell
docker-compose logs -f
```

### 4. Vérifier que tout fonctionne

**Dans Docker Desktop:**
- Aller dans l'onglet "Containers"
- Vous devez voir 8 conteneurs "running":
  - ✅ bsic-frontend
  - ✅ bsic-backend
  - ✅ bsic-mysql
  - ✅ bsic-postgres-keycloak
  - ✅ bsic-keycloak
  - ✅ bsic-redis
  - ✅ bsic-prometheus
  - ✅ bsic-grafana

**En PowerShell:**
```powershell
docker-compose ps
```

### 5. Accéder à l'application

| Service | URL | Identifiants |
|---------|-----|--------------|
| **Application** | http://localhost | admin / admin123 |
| **Backend API** | http://localhost:8080/actuator/health | - |
| **Keycloak Admin** | http://localhost:8180 | admin / admin |
| **Grafana** | http://localhost:3000 | admin / admin |

---

## Développement

### Configuration du Debug Backend dans IntelliJ

1. **Créer une configuration de debug distant**
   - Run → Edit Configurations
   - Cliquer "+" → Remote JVM Debug
   - Nom: "Docker Backend Debug"
   - Host: `localhost`
   - Port: `5005`
   - Cliquer "OK"

2. **Démarrer le debug**
   - Mettre un breakpoint dans votre code
   - Cliquer sur l'icône debug à côté de "Docker Backend Debug"
   - IntelliJ se connecte au backend dans Docker

### Développement Frontend

1. **Modification du code**
   - Modifier les fichiers dans `src/`
   - Les changements nécessitent un rebuild

2. **Rebuild après modification**
   ```powershell
   # Arrêter
   docker-compose stop frontend

   # Rebuild
   docker-compose build frontend

   # Redémarrer
   docker-compose up -d frontend
   ```

3. **Ou rebuild complet**
   ```powershell
   docker-compose down
   docker-compose up -d --build
   ```

### Voir les logs dans IntelliJ

1. **Installer le plugin Docker**
   - File → Settings → Plugins
   - Rechercher "Docker"
   - Installer et redémarrer

2. **Connecter Docker**
   - View → Tool Windows → Services
   - Cliquer "+" → Docker → Docker Desktop
   - Vous voyez tous vos conteneurs

3. **Voir les logs**
   - Clic droit sur un conteneur → "Show Logs"

---

## Dépannage

### Docker Desktop ne démarre pas

**Problème**: "Docker Desktop starting..." sans fin

**Solutions**:
1. Vérifier que WSL 2 est installé
   ```powershell
   wsl --list --verbose
   ```

2. Mettre à jour WSL
   ```powershell
   wsl --update
   ```

3. Redémarrer Windows

### Port déjà utilisé

**Erreur**: "Port 8080 is already in use"

**Solutions**:
1. Trouver le processus
   ```powershell
   netstat -ano | findstr :8080
   ```

2. Tuer le processus
   ```powershell
   taskkill /PID <PID> /F
   ```

3. Ou changer le port dans `.env`
   ```
   BACKEND_PORT=8081
   ```

### Maven ne télécharge pas les dépendances

**Solutions**:
1. Vérifier les paramètres proxy
   - File → Settings → Appearance & Behavior → System Settings → HTTP Proxy

2. Forcer le téléchargement
   - Clic droit sur `pom.xml`
   - Maven → Reload Project

3. Nettoyer le cache Maven
   ```powershell
   cd backend-java
   mvnw clean install -U
   ```

### Le frontend ne se build pas

**Erreur**: npm install échoue

**Solutions**:
1. Nettoyer le cache npm
   ```powershell
   npm cache clean --force
   rm -r node_modules
   npm install
   ```

2. Utiliser legacy peer deps
   ```powershell
   npm install --legacy-peer-deps
   ```

### Docker: "no space left on device"

**Solutions**:
1. Nettoyer Docker
   ```powershell
   docker system prune -a --volumes
   ```

2. Augmenter l'espace disque
   - Docker Desktop → Settings → Resources → Disk image size
   - Augmenter à 100 GB

### Impossible de se connecter à MySQL

**Solutions**:
1. Vérifier que MySQL est démarré
   ```powershell
   docker-compose ps mysql
   ```

2. Voir les logs MySQL
   ```powershell
   docker-compose logs mysql
   ```

3. Se connecter manuellement
   ```powershell
   docker exec -it bsic-mysql mysql -u root -p
   # Mot de passe: rootpassword (dev)
   ```

---

## Commandes Utiles Windows

### PowerShell

```powershell
# Voir tous les conteneurs
docker ps -a

# Arrêter tous les services
docker-compose down

# Arrêter et supprimer les volumes (ATTENTION: perte de données!)
docker-compose down -v

# Rebuild tout
docker-compose build --no-cache

# Voir les logs
docker-compose logs -f backend

# Entrer dans un conteneur
docker exec -it bsic-backend sh

# Nettoyer Docker
docker system prune -a
```

### Git Bash

```bash
# Les scripts .sh fonctionnent directement
./docker-start.sh dev
./docker-stop.sh
./docker-rebuild.sh dev
./docker-backup.sh
./docker-logs.sh backend
```

---

## Workflow Recommandé

### Développement Quotidien

1. **Matin**
   ```powershell
   # Démarrer Docker Desktop (si pas auto-start)
   # Démarrer les services
   cd C:\Projects\bsic-data-quality
   docker-compose up -d

   # Ouvrir IntelliJ
   ```

2. **Développement**
   - Modifier le code dans IntelliJ
   - Rebuild si nécessaire
   - Tester dans le navigateur

3. **Soir**
   ```powershell
   # Optionnel: arrêter les services
   docker-compose stop

   # Ou laisser tourner (recommandé)
   ```

### Avant un Commit Git

```powershell
# Vérifier que tout build
npm run build

cd backend-java
mvnw clean package

# Tester l'application
# Committer
git add .
git commit -m "Description des changements"
git push
```

---

## Raccourcis IntelliJ Utiles

| Action | Raccourci |
|--------|-----------|
| Rechercher partout | Double Shift |
| Rechercher fichier | Ctrl + Shift + N |
| Rechercher classe | Ctrl + N |
| Terminal | Alt + F12 |
| Run | Shift + F10 |
| Debug | Shift + F9 |
| Services (Docker) | Alt + 8 |
| Git | Alt + 9 |
| Formater le code | Ctrl + Alt + L |
| Optimiser imports | Ctrl + Alt + O |
| Refactor | Ctrl + Alt + Shift + T |

---

## Ressources Supplémentaires

### Documentation
- [DOCKER_QUICKSTART.md](./DOCKER_QUICKSTART.md) - Démarrage rapide
- [DOCKER_README.md](./DOCKER_README.md) - Documentation complète
- [DOCKER_ARCHITECTURE.md](./DOCKER_ARCHITECTURE.md) - Architecture

### Liens Utiles
- **Docker Desktop**: https://docs.docker.com/desktop/windows/
- **IntelliJ IDEA**: https://www.jetbrains.com/help/idea/
- **Spring Boot**: https://spring.io/guides
- **React**: https://react.dev/

---

## Support

En cas de problème:

1. Vérifier les logs: `docker-compose logs`
2. Vérifier Docker Desktop (onglet Containers)
3. Redémarrer: `docker-compose restart`
4. En dernier recours: `docker-compose down -v` puis `docker-compose up -d --build`

---

**Prêt à développer! 🚀**

Commencez par: `docker-compose up -d`
