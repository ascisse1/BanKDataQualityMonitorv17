# Guide de Démarrage - Authentification Keycloak

## Problème Résolu

**Erreur précédente** : HTTP Status 404 sur `http://localhost:5174/oauth2/authorization/keycloak`

**Cause** : Le frontend essayait d'accéder à l'endpoint OAuth2 localement au lieu de le déléguer au backend Spring Boot.

**Solution** : Configuration du proxy Vite et utilisation d'URLs relatives pour l'authentification.

## Architecture

```
┌──────────────────┐      Proxy Vite       ┌──────────────────┐
│  Frontend React  │ ───────────────────▶  │  Spring Boot     │
│  localhost:5174  │  /oauth2, /login, /api │  localhost:8080  │
└──────────────────┘                        └────────┬─────────┘
                                                     │
                                                     ▼
                                            ┌──────────────────┐
                                            │    Keycloak      │
                                            │  localhost:9083  │
                                            └──────────────────┘
```

## Étapes de Démarrage

### 1️⃣ Démarrer les Services Docker

```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
```

Cela démarre :
- MySQL (port 3306)
- Keycloak (port 9083)
- Redis (port 6379)

**Vérification** :
```powershell
docker-compose -f src/main/docker/services.yml ps
```

### 2️⃣ Démarrer le Backend Spring Boot

```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

**Attendez** le message :
```
Started DataQualityBackendApplication in XX.XXX seconds
```

**Vérification** :
```powershell
# PowerShell
Invoke-WebRequest -Uri "http://localhost:8080/api/actuator/health" -UseBasicParsing
```

### 3️⃣ Tester Keycloak

```powershell
.\test-keycloak.ps1
```

Ce script vérifie :
- ✓ Keycloak accessible
- ✓ Realm 'bsic-bank' configuré
- ✓ Backend Spring Boot opérationnel

### 4️⃣ Démarrer le Frontend

```powershell
npm run dev
```

Le frontend démarre sur **http://localhost:5174**

## Test de Connexion

### 1. Ouvrir l'Application

Ouvrez votre navigateur : **http://localhost:5174**

### 2. Cliquer sur "Se Connecter"

Le frontend vous redirige vers `/oauth2/authorization/keycloak` qui est automatiquement proxifié vers le backend Spring Boot.

### 3. Connexion Keycloak

Vous êtes redirigé vers Keycloak (port 9083) pour vous connecter :

**Comptes de test** :
- **Admin** : `admin@bsic.ci` / `admin123`
- **Auditor** : `auditor@bsic.ci` / `auditor123`
- **Agency** : `agency1@bsic.ci` / `agency123`

### 4. Redirection Automatique

Après connexion, vous êtes redirigé vers : **http://localhost:5174/dashboard**

## Configuration des Fichiers

### `.env` (Racine du projet)

```env
# Backend API
VITE_API_BASE_URL=http://localhost:8080/api

# Keycloak
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
KEYCLOAK_REALM=bsic-bank
KEYCLOAK_CLIENT_ID=bdqm-backend
KEYCLOAK_ADMIN_CLIENT_SECRET=mM84Od4Uy10A0HImckJq4ARj29SLOPvp

# MySQL
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=Bamako@2209
DB_NAME=bank_data_quality

# CORS
CORS_ORIGINS=http://localhost:5173,http://localhost:5174,http://localhost:3000,http://localhost:9083
```

### `vite.config.ts` (Déjà configuré)

Le proxy Vite redirige automatiquement :
- `/oauth2/*` → `http://localhost:8080/oauth2/*`
- `/login/*` → `http://localhost:8080/login/*`
- `/logout` → `http://localhost:8080/logout`
- `/api/*` → `http://localhost:8080/api/*`

### `SessionAuthProvider.tsx` (Déjà corrigé)

Utilise des URLs relatives pour profiter du proxy Vite :
```typescript
// Login
window.location.href = '/oauth2/authorization/keycloak';  // ✓ Proxifié par Vite

// Logout
fetch('/logout', { ... });  // ✓ Proxifié par Vite

// Check auth
fetch(`${API_BASE_URL}/me`, { ... });  // ✓ Utilise VITE_API_BASE_URL
```

## Résolution des Problèmes

### Erreur : "Connection refused" sur port 9083

**Cause** : Keycloak n'est pas démarré

**Solution** :
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d keycloak
```

### Erreur : "404 Not Found" après connexion Keycloak

**Cause** : Le `redirect_uri` dans Keycloak ne correspond pas

**Solution** : Vérifier dans `backend-java/src/main/docker/realm-config/bsic-bank-realm.json` :
```json
"redirectUris": [
  "http://localhost:8080/*",
  "http://localhost:8080/login/oauth2/code/*",
  "http://localhost:5174/*"
]
```

### Erreur : "CORS policy"

**Cause** : Le backend n'autorise pas l'origine du frontend

**Solution** : Vérifier `application.yml` :
```yaml
app:
  cors:
    allowed-origins: http://localhost:5173,http://localhost:5174,http://localhost:3000,http://localhost:9083
```

### Session expirée

**Cause** : Session HTTP expirée (timeout 30 minutes)

**Solution** : Reconnectez-vous, Spring Security créera une nouvelle session

## Ports Utilisés

| Service | Port | URL |
|---------|------|-----|
| Frontend (Vite) | 5174 | http://localhost:5174 |
| Backend (Spring Boot) | 8080 | http://localhost:8080/api |
| Keycloak | 9083 | http://localhost:9083 |
| MySQL | 3306 | localhost:3306 |
| Redis | 6379 | localhost:6379 |

## Logs Utiles

### Backend Spring Boot
```powershell
# Depuis backend-java/
tail -f logs/application.log
```

### Logs Docker
```powershell
# Keycloak
docker logs -f bdqm-keycloak-1

# MySQL
docker logs -f bdqm-mysql-1
```

## URLs Importantes

### Application
- **Frontend** : http://localhost:5174
- **API Backend** : http://localhost:8080/api
- **Health Check** : http://localhost:8080/api/actuator/health

### Keycloak
- **Console Admin** : http://localhost:9083/admin (admin/admin)
- **Realm** : http://localhost:9083/realms/bsic-bank
- **OpenID Config** : http://localhost:9083/realms/bsic-bank/.well-known/openid-configuration

### OAuth2 Endpoints (Spring Security)
- **Login** : http://localhost:8080/oauth2/authorization/keycloak
- **Callback** : http://localhost:8080/login/oauth2/code/keycloak
- **User Info** : http://localhost:8080/api/me
- **Logout** : http://localhost:8080/logout

## Sécurité

### Stockage des Tokens
- ✓ Tokens OAuth2 stockés **côté serveur** dans la session HTTP
- ✓ Aucun token exposé au JavaScript (protection XSS)
- ✓ Cookies HttpOnly pour les sessions
- ✓ Protection CSRF automatique via Spring Security

### Cookies
- **JSESSIONID** : Session HTTP (HttpOnly, Secure en production)
- **XSRF-TOKEN** : Token CSRF (lisible par JavaScript pour inclusion dans headers)

## Support

Si vous rencontrez des problèmes :

1. **Exécutez le script de diagnostic** :
   ```powershell
   .\test-keycloak.ps1
   ```

2. **Vérifiez les logs** :
   ```powershell
   # Backend
   tail -f backend-java/logs/application.log

   # Keycloak
   docker logs -f bdqm-keycloak-1
   ```

3. **Consultez la documentation** :
   - `GUIDE_AUTHENTIFICATION.md` - Architecture détaillée
   - `CLAUDE.md` - Instructions du projet

## Prochaines Étapes

Une fois connecté, vous pouvez :
1. Explorer le **Dashboard** avec les statistiques de qualité des données
2. Consulter les **Anomalies** détectées
3. Créer des **Tickets** pour correction (4 Eyes workflow)
4. Gérer les **Utilisateurs** (rôle ADMIN uniquement)
5. Configurer les **Règles de validation**
