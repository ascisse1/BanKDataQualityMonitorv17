# Guide de Démarrage Complet de l'Application

## Situation Actuelle

✅ **Keycloak** : Démarré et configuré correctement (realm 'bsic-bank' importé)
✅ **Frontend** : Démarré sur http://localhost:5174
❌ **Backend Spring Boot** : NON démarré (erreurs ECONNREFUSED)
❓ **MySQL** : État à vérifier
❓ **Redis** : État à vérifier

## Architecture des Services

```
Frontend (Vite)           Backend (Spring Boot)        Keycloak
Port 5174                 Port 8080                    Port 9083
     │                           │                          │
     │  HTTP Requests            │   OAuth2 Flow            │
     ├──────────────────────────>│<─────────────────────────┤
     │  (Session Cookie)         │                          │
     │                           │                          │
     │                           ▼                          │
     │                      MySQL (Port 3306)               │
     │                      Redis (Port 6379)               │
```

## Ordre de Démarrage des Services

### 1. Services Infrastructure (Docker)

```powershell
# Démarrer MySQL et Redis
docker compose up -d mysql redis

# Vérifier qu'ils sont démarrés
docker ps
```

Vous devriez voir :
- `bsic-mysql` ou similaire (Port 3306)
- `bsic-redis` ou similaire (Port 6379)

### 2. Keycloak (Déjà démarré ✅)

```powershell
cd backend-java/src/main/docker
docker compose -f keycloak.yml ps
```

Devrait montrer : `bdqm-keycloak-1` avec status "Up"

### 3. Backend Spring Boot (À démarrer)

**Option A : Avec Maven (Recommandé pour le développement)**

```powershell
# Depuis la racine du projet
cd backend-java
mvn clean spring-boot:run
```

**Option B : Avec Docker**

```powershell
# Depuis la racine du projet
docker compose -f docker-compose.dev.yml up -d backend
```

**Option C : Avec Java directement**

```powershell
cd backend-java
mvn clean package -DskipTests
java -jar target/bsic-data-quality-backend-*.jar
```

### 4. Frontend (Déjà démarré ✅)

```powershell
# Depuis la racine du projet
npm run dev
```

## Commandes Rapides pour Tout Démarrer

### Méthode 1 : Docker Compose (Tout en un)

```powershell
# Depuis la racine du projet
docker compose -f docker-compose.dev.yml up -d

# Logs en temps réel
docker compose -f docker-compose.dev.yml logs -f
```

### Méthode 2 : Services séparés (Recommandé pour développement)

**Terminal 1 : Infrastructure**
```powershell
docker compose up -d mysql redis
cd backend-java/src/main/docker
docker compose -f keycloak.yml up -d
```

**Terminal 2 : Backend**
```powershell
cd backend-java
mvn spring-boot:run
```

**Terminal 3 : Frontend**
```powershell
npm run dev
```

## Vérification de l'État des Services

### Script PowerShell de Vérification

```powershell
# Vérifier MySQL
$mysqlStatus = docker ps --filter "name=mysql" --format "{{.Status}}"
if ($mysqlStatus -match "Up") {
    Write-Host "✓ MySQL est en cours d'exécution" -ForegroundColor Green
} else {
    Write-Host "✗ MySQL n'est pas démarré" -ForegroundColor Red
}

# Vérifier Redis
$redisStatus = docker ps --filter "name=redis" --format "{{.Status}}"
if ($redisStatus -match "Up") {
    Write-Host "✓ Redis est en cours d'exécution" -ForegroundColor Green
} else {
    Write-Host "✗ Redis n'est pas démarré" -ForegroundColor Red
}

# Vérifier Keycloak
$keycloakStatus = docker ps --filter "name=keycloak" --format "{{.Status}}"
if ($keycloakStatus -match "Up") {
    Write-Host "✓ Keycloak est en cours d'exécution" -ForegroundColor Green

    # Tester la connectivité
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:9083/health" -UseBasicParsing -TimeoutSec 5
        Write-Host "✓ Keycloak répond correctement" -ForegroundColor Green
    } catch {
        Write-Host "⚠ Keycloak ne répond pas encore" -ForegroundColor Yellow
    }
} else {
    Write-Host "✗ Keycloak n'est pas démarré" -ForegroundColor Red
}

# Vérifier Backend
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Backend Spring Boot est en cours d'exécution" -ForegroundColor Green
} catch {
    Write-Host "✗ Backend Spring Boot n'est pas démarré" -ForegroundColor Red
}

# Vérifier Frontend
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5174" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Frontend est en cours d'exécution" -ForegroundColor Green
} catch {
    Write-Host "✗ Frontend n'est pas démarré" -ForegroundColor Red
}
```

## Résolution des Problèmes Courants

### Erreur : "Connection refused to localhost:3306" (MySQL)

**Solution :**
```powershell
# Démarrer MySQL
docker compose up -d mysql

# Ou créer manuellement
docker run -d --name bsic-mysql \
  -e MYSQL_ROOT_PASSWORD=Bamako@2209 \
  -e MYSQL_DATABASE=bank_data_quality \
  -e MYSQL_USER=root \
  -p 3306:3306 \
  mysql:8.0
```

### Erreur : "Connection refused to localhost:6379" (Redis)

**Solution :**
```powershell
# Démarrer Redis
docker compose up -d redis

# Ou créer manuellement
docker run -d --name bsic-redis \
  -p 6379:6379 \
  redis:7-alpine
```

### Erreur : "Connection refused to localhost:9083" (Keycloak)

**Solution :**
```powershell
cd backend-java/src/main/docker
docker compose -f keycloak.yml up -d

# Attendre 30 secondes pour que Keycloak démarre
Start-Sleep -Seconds 30

# Vérifier les logs
docker compose -f keycloak.yml logs -f keycloak
```

### Erreur : Backend Spring Boot ne démarre pas

**Vérifier les logs :**
```powershell
cd backend-java
mvn spring-boot:run

# Ou si lancé avec Docker
docker compose -f docker-compose.dev.yml logs backend
```

**Erreurs communes :**

1. **Port 8080 déjà utilisé**
   ```powershell
   # Trouver le processus
   netstat -ano | findstr :8080

   # Tuer le processus (remplacer PID)
   taskkill /PID <PID> /F
   ```

2. **MySQL non accessible**
   - Vérifier que MySQL est démarré : `docker ps`
   - Vérifier les credentials dans `.env` ou `application.yml`

3. **Keycloak non accessible**
   - Vérifier que Keycloak est démarré : `docker ps`
   - Vérifier l'URL dans `application.yml` : `http://localhost:9083`

## Test de Connexion Complet

Une fois tous les services démarrés :

1. **Ouvrir le navigateur** : http://localhost:5174
2. **Cliquer sur "Se connecter"**
3. **Devrait rediriger vers Keycloak** : http://localhost:9083/realms/bsic-bank/...
4. **Se connecter avec** :
   - Username : `admin@bsic.ci`
   - Password : `admin123`
5. **Devrait rediriger vers le dashboard** : http://localhost:5174/dashboard

## Variables d'Environnement Importantes

Vérifier dans `.env` ou définir dans l'environnement :

```bash
# MySQL
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=Bamako@2209
DB_NAME=bank_data_quality

# Keycloak
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_REALM=bsic-bank

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
```

## Logs Utiles

### Tous les logs Docker
```powershell
docker compose logs -f
```

### Logs Backend
```powershell
# Si démarré avec Maven
# Les logs s'affichent dans le terminal

# Si démarré avec Docker
docker compose -f docker-compose.dev.yml logs -f backend

# Fichier de logs
cat backend-java/logs/application.log
```

### Logs Frontend
```powershell
# Les logs Vite s'affichent dans le terminal où vous avez lancé npm run dev

# Logs navigateur : F12 → Console
```

## Prochaine Étape : Démarrer le Backend

Exécutez cette commande dans un nouveau terminal PowerShell :

```powershell
cd backend-java
mvn spring-boot:run
```

Attendez de voir :
```
Started DataQualityBackendApplication in X.XXX seconds
```

Puis retournez au navigateur sur http://localhost:5174 et essayez de vous connecter.
