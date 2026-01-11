# Guide d'Export du Projet

## Comment récupérer ce projet sur votre machine Windows 11

### Étape 1: Télécharger le projet

Vous avez plusieurs options pour récupérer le projet:

#### Option A: Depuis cette interface (Recommandé)

1. **Télécharger tout le projet**
   - Cliquer sur le bouton de téléchargement dans l'interface
   - Ou créer une archive du projet complet
   - Sauvegarder dans `C:\Projects\bsic-data-quality`

#### Option B: Depuis un repository Git

Si le projet est sur GitHub/GitLab:

```powershell
# Dans PowerShell
cd C:\Projects
git clone <URL_DU_REPOSITORY> bsic-data-quality
cd bsic-data-quality
```

### Étape 2: Installer les prérequis

Vous devez installer ces logiciels dans l'ordre:

1. **Docker Desktop pour Windows**
   - URL: https://www.docker.com/products/docker-desktop/
   - Version: Dernière version stable
   - Temps: 10 minutes

2. **Git pour Windows** (si Option B)
   - URL: https://git-scm.com/download/win
   - Temps: 5 minutes

3. **IntelliJ IDEA**
   - Community (gratuit): https://www.jetbrains.com/idea/download/
   - Ou Ultimate (30 jours d'essai gratuit)
   - Temps: 10 minutes

4. **Node.js LTS**
   - URL: https://nodejs.org/
   - Prendre la version LTS (20.x)
   - Temps: 5 minutes

**Total temps d'installation: ~30 minutes**

### Étape 3: Structure du projet téléchargé

Après téléchargement, vérifiez que vous avez cette structure:

```
C:\Projects\bsic-data-quality\
│
├── 📁 backend-java/              # Backend Spring Boot
│   ├── src/                      # Code source Java
│   ├── pom.xml                   # Configuration Maven
│   └── Dockerfile                # Docker backend
│
├── 📁 src/                       # Frontend React
│   ├── components/               # Composants React
│   ├── pages/                    # Pages de l'application
│   └── services/                 # Services API
│
├── 📁 keycloak/                  # Configuration auth
├── 📁 monitoring/                # Prometheus + Grafana
├── 📁 scripts/                   # Scripts utilitaires
│
├── 🐳 Docker Files:
├── docker-compose.yml            # Configuration principale
├── docker-compose.dev.yml        # Mode développement
├── docker-compose.prod.yml       # Mode production
├── Dockerfile.frontend           # Build frontend
├── nginx.conf                    # Configuration nginx
│
├── 🔧 Scripts Windows (PowerShell):
├── docker-start.ps1              # Démarrer tout
├── docker-stop.ps1               # Arrêter tout
├── docker-rebuild.ps1            # Reconstruire
├── docker-logs.ps1               # Voir les logs
│
├── 🔧 Scripts Linux/Mac (Bash):
├── docker-start.sh               # Pour Git Bash sur Windows
├── docker-stop.sh
├── docker-rebuild.sh
├── docker-backup.sh
├── docker-logs.sh
│
├── ⚙️ Configuration:
├── .env.example                  # Template de configuration
├── package.json                  # Dépendances frontend
│
└── 📚 Documentation:
    ├── GUIDE_WINDOWS_INTELLIJ.md # Ce guide détaillé
    ├── DOCKER_README.md          # Documentation Docker
    ├── DOCKER_QUICKSTART.md      # Démarrage rapide
    └── EXPORT_PROJET.md          # Ce fichier
```

### Étape 4: Première configuration

1. **Ouvrir PowerShell en tant qu'Administrateur**
   - Clic droit sur le menu Démarrer
   - "Windows PowerShell (Admin)" ou "Terminal (Admin)"

2. **Naviguer vers le projet**
   ```powershell
   cd C:\Projects\bsic-data-quality
   ```

3. **Créer le fichier .env**
   ```powershell
   Copy-Item .env.example .env
   ```

4. **Autoriser l'exécution de scripts PowerShell** (une seule fois)
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Étape 5: Démarrage

1. **Démarrer Docker Desktop**
   - Ouvrir Docker Desktop
   - Attendre que l'icône devienne verte (Docker running)

2. **Démarrer l'application**
   ```powershell
   .\docker-start.ps1 dev
   ```

3. **Attendre 5-10 minutes**
   - Premier démarrage: téléchargement des images Docker
   - Build du frontend et backend
   - Initialisation des bases de données

4. **Accéder à l'application**
   - Ouvrir Chrome/Edge
   - Aller sur: http://localhost
   - Login: `admin` / `admin123`

### Étape 6: Ouvrir dans IntelliJ IDEA

1. **Lancer IntelliJ IDEA**

2. **Ouvrir le projet**
   - File → Open
   - Sélectionner `C:\Projects\bsic-data-quality`
   - Cliquer "OK"

3. **IntelliJ va automatiquement:**
   - Détecter le projet Maven (backend)
   - Détecter le projet Node.js (frontend)
   - Proposer d'installer le JDK 17 si absent

4. **Attendre l'indexation**
   - Première ouverture: 5-10 minutes
   - IntelliJ indexe tous les fichiers

5. **Installer les plugins recommandés**
   - Docker
   - .env files support
   - GitToolBox (si vous utilisez Git)

### Étape 7: Vérification

**Vérifier que tout fonctionne:**

1. **Dans Docker Desktop**
   - Onglet "Containers"
   - 8 conteneurs doivent être "running" (vert)

2. **Dans le navigateur**
   - http://localhost → Application frontend
   - http://localhost:8080/actuator/health → Backend API
   - http://localhost:8180 → Keycloak

3. **Dans IntelliJ**
   - View → Tool Windows → Services
   - Connecter Docker Desktop
   - Vous voyez tous les conteneurs

---

## Commandes Essentielles

### Démarrage quotidien

```powershell
# Démarrer Docker Desktop (si pas auto-start)
# Puis:
cd C:\Projects\bsic-data-quality
.\docker-start.ps1 dev
```

### Voir les logs

```powershell
# Tous les logs
docker-compose logs -f

# Un service spécifique
.\docker-logs.ps1 backend
.\docker-logs.ps1 frontend
```

### Arrêter l'application

```powershell
.\docker-stop.ps1
```

### Reconstruire après modification du code

```powershell
.\docker-rebuild.ps1 dev
```

### Voir l'état des services

```powershell
docker-compose ps
```

---

## Alternative: Utiliser Git Bash

Si vous préférez utiliser les scripts `.sh`:

1. **Installer Git pour Windows** (inclut Git Bash)

2. **Ouvrir Git Bash**
   - Clic droit dans `C:\Projects\bsic-data-quality`
   - "Git Bash Here"

3. **Utiliser les scripts bash**
   ```bash
   ./docker-start.sh dev
   ./docker-stop.sh
   ./docker-rebuild.sh dev
   ./docker-backup.sh
   ./docker-logs.sh backend
   ```

---

## Accès aux services

| Service | URL | Port | Identifiants |
|---------|-----|------|--------------|
| **Application Frontend** | http://localhost | 80 | admin / admin123 |
| **Backend API** | http://localhost:8080 | 8080 | - |
| **Swagger UI** | http://localhost:8080/swagger-ui.html | 8080 | - |
| **Actuator** | http://localhost:8080/actuator | 8080 | - |
| **Keycloak Admin** | http://localhost:8180 | 8180 | admin / admin |
| **Grafana** | http://localhost:3000 | 3000 | admin / admin |
| **Prometheus** | http://localhost:9090 | 9090 | - |

---

## Bases de données

### MySQL (Application)
```powershell
# Connexion via Docker
docker exec -it bsic-mysql mysql -u bsic_user -pbsic_password bank_data_quality

# Ou via un client MySQL externe:
# Host: localhost
# Port: 3306
# User: bsic_user
# Password: bsic_password
# Database: bank_data_quality
```

### PostgreSQL (Keycloak)
```powershell
# Connexion via Docker
docker exec -it bsic-postgres-keycloak psql -U keycloak keycloak

# Ou via pgAdmin:
# Host: localhost
# Port: 5433
# User: keycloak
# Password: keycloak_password
# Database: keycloak
```

### Redis
```powershell
# Connexion via Docker
docker exec -it bsic-redis redis-cli

# Test
127.0.0.1:6379> PING
PONG
```

---

## Configuration personnalisée

### Modifier les ports

Si les ports par défaut sont déjà utilisés, modifier `.env`:

```env
# Exemple: utiliser d'autres ports
FRONTEND_PORT=8000
BACKEND_PORT=8081
MYSQL_PORT=3307
KEYCLOAK_PORT=8280
REDIS_PORT=6380
GRAFANA_PORT=3001
PROMETHEUS_PORT=9091
```

### Modifier les mots de passe

En production, changez les mots de passe dans `.env`:

```env
DB_PASSWORD=mon_mot_de_passe_securise
REDIS_PASSWORD=mot_de_passe_redis
JWT_SECRET=nouveau_secret_en_base64
```

---

## Dépannage Rapide

### Problème: "Port already in use"

```powershell
# Trouver quel processus utilise le port 8080
netstat -ano | findstr :8080

# Tuer le processus (remplacer PID)
taskkill /PID 12345 /F
```

### Problème: Docker Desktop ne démarre pas

1. Redémarrer Windows
2. Vérifier WSL 2:
   ```powershell
   wsl --list --verbose
   wsl --update
   ```

### Problème: Services ne démarrent pas

```powershell
# Voir les logs
docker-compose logs

# Nettoyer et redémarrer
docker-compose down -v
docker system prune -a
.\docker-start.ps1 dev
```

### Problème: Manque d'espace disque

```powershell
# Voir l'utilisation
docker system df

# Nettoyer (attention: perte de données!)
docker system prune -a --volumes
```

---

## Documentation Complète

- **Guide Windows + IntelliJ**: [GUIDE_WINDOWS_INTELLIJ.md](./GUIDE_WINDOWS_INTELLIJ.md)
- **Documentation Docker**: [DOCKER_README.md](./DOCKER_README.md)
- **Démarrage Rapide**: [DOCKER_QUICKSTART.md](./DOCKER_QUICKSTART.md)
- **Architecture**: [DOCKER_ARCHITECTURE.md](./DOCKER_ARCHITECTURE.md)

---

## Résumé: Les 7 étapes

1. ✅ Télécharger le projet → `C:\Projects\bsic-data-quality`
2. ✅ Installer Docker Desktop
3. ✅ Installer IntelliJ IDEA
4. ✅ Installer Node.js
5. ✅ Copier `.env.example` vers `.env`
6. ✅ Exécuter `.\docker-start.ps1 dev`
7. ✅ Ouvrir http://localhost

**Temps total: ~1 heure (incluant téléchargements)**

---

## Support

Pour toute question:
1. Consulter [GUIDE_WINDOWS_INTELLIJ.md](./GUIDE_WINDOWS_INTELLIJ.md)
2. Voir les logs: `docker-compose logs`
3. Vérifier Docker Desktop (onglet Containers)

---

**Bon développement! 🚀**
