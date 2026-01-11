# Guide d'Authentification - BSIC Bank Data Quality Monitor

## Architecture d'Authentification

L'application utilise le **pattern BFF (Backend For Frontend)** avec Keycloak pour l'authentification OAuth2/OIDC.

### Flux d'Authentification

```
┌─────────────┐         ┌──────────────────┐         ┌──────────────┐
│   Frontend  │         │  Spring Boot     │         │   Keycloak   │
│ (React SPA) │         │   (Backend)      │         │   (OAuth2)   │
└──────┬──────┘         └────────┬─────────┘         └───────┬──────┘
       │                         │                           │
       │ 1. GET /login           │                           │
       ├────────────────────────>│                           │
       │                         │                           │
       │ 2. Redirect to Keycloak │                           │
       │<────────────────────────┤                           │
       │                         │                           │
       │ 3. Login form           │                           │
       ├─────────────────────────┼──────────────────────────>│
       │                         │                           │
       │ 4. Auth code redirect   │                           │
       │<────────────────────────┼───────────────────────────┤
       │                         │                           │
       │ 5. Forward auth code    │                           │
       ├────────────────────────>│                           │
       │                         │ 6. Exchange code          │
       │                         ├──────────────────────────>│
       │                         │                           │
       │                         │ 7. Access Token           │
       │                         │<──────────────────────────┤
       │                         │                           │
       │ 8. Set session cookie   │                           │
       │<────────────────────────┤                           │
       │                         │                           │
```

### Avantages de cette Architecture

1. **Sécurité renforcée** : Les tokens OAuth2 sont stockés côté serveur dans la session HTTP
2. **Protection XSS** : Aucun token n'est exposé au JavaScript du frontend
3. **CSRF Protection** : Protection automatique via Spring Security
4. **Session HttpOnly** : Cookies de session protégés contre le vol XSS

## Configuration Requise

### 1. Variables d'Environnement

Fichier `.env` :
```bash
# Backend API
VITE_API_BASE_URL=http://localhost:8080/api

# Keycloak
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
KEYCLOAK_REALM=bsic-bank
KEYCLOAK_CLIENT_ID=bdqm-backend
```

### 2. Keycloak

#### Démarrage avec Docker
```bash
cd backend-java
docker-compose -f src/main/docker/services.yml up -d keycloak
```

#### Configuration
- **URL** : http://localhost:9083
- **Realm** : bsic-bank
- **Client** : bdqm-backend
- **Admin** : admin / admin

### 3. Backend Spring Boot

```bash
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

Le backend démarre sur **http://localhost:8080**

### 4. Frontend React

```bash
npm run dev
```

Le frontend démarre sur **http://localhost:5174**

## Test de Connexion

### Script de Test PowerShell
```powershell
.\test-keycloak.ps1
```

Ce script vérifie :
- Keycloak est accessible (port 9083)
- Le realm 'bsic-bank' existe
- Le backend Spring Boot répond

### Test Manuel

1. **Ouvrez** http://localhost:5174
2. **Cliquez** sur "Se connecter"
3. **Vous serez redirigé** vers http://localhost:8080/api/oauth2/authorization/keycloak
4. **Spring Boot vous redirige** vers Keycloak (http://localhost:9083)
5. **Connectez-vous** avec un compte de test
6. **Vous êtes redirigé** vers http://localhost:5174/dashboard

## Utilisateurs de Test

Le realm Keycloak est pré-configuré avec ces comptes :

| Username | Email | Password | Rôle | Description |
|----------|-------|----------|------|-------------|
| admin | admin@bsic.ci | admin123 | ADMIN | Administrateur avec accès complet |
| auditor | auditor@bsic.ci | auditor123 | AUDITOR | Auditeur avec lecture et validation |
| agency1 | agency1@bsic.ci | agency123 | AGENCY_USER | Utilisateur agence (ABJ001) |

## Résolution des Problèmes

### Erreur 404 : /oauth2/authorization/keycloak

**Cause** : Le frontend essaie d'accéder à cette route localement au lieu du backend

**Solution** : Vérifiez que `VITE_API_BASE_URL` dans `.env` pointe vers `http://localhost:8080/api`

### Keycloak inaccessible

**Symptômes** : Erreur de connexion refusée vers localhost:9083

**Solution** :
```bash
cd backend-java
docker-compose -f src/main/docker/services.yml up -d keycloak
```

### Backend ne démarre pas

**Symptômes** : Erreur de connexion à MySQL

**Solution** :
```bash
# Démarrer MySQL
cd backend-java
docker-compose -f src/main/docker/services.yml up -d mysql

# Vérifier la connexion
mysql -h 127.0.0.1 -P 3306 -u root -pBamako@2209 bank_data_quality
```

### Session expirée

**Cause** : La session HTTP a expiré (timeout 30 minutes)

**Solution** : Reconnectez-vous, la session sera automatiquement renouvelée

### Erreur CORS

**Symptômes** : Erreur "CORS policy: No 'Access-Control-Allow-Origin' header"

**Solution** : Vérifiez que `CORS_ORIGINS` dans `.env` inclut `http://localhost:5174`

## Endpoints Importants

### Backend (Port 8080)

| Endpoint | Description |
|----------|-------------|
| `/api/oauth2/authorization/keycloak` | Initie le flux OAuth2 |
| `/api/login/oauth2/code/keycloak` | Callback OAuth2 (automatique) |
| `/api/me` | Info utilisateur connecté |
| `/api/logout` | Déconnexion |
| `/api/actuator/health` | Health check |

### Keycloak (Port 9083)

| Endpoint | Description |
|----------|-------------|
| `/realms/bsic-bank/.well-known/openid-configuration` | Configuration OIDC |
| `/realms/bsic-bank/protocol/openid-connect/auth` | Authorization endpoint |
| `/realms/bsic-bank/protocol/openid-connect/token` | Token endpoint |
| `/admin` | Console d'administration |

## Sécurité

### Protection CSRF

Spring Security génère automatiquement un token CSRF stocké dans le cookie `XSRF-TOKEN`.

Le frontend doit l'inclure dans les requêtes POST/PUT/DELETE :
```typescript
const csrfToken = getCsrfTokenFromCookie();
fetch('/api/logout', {
  method: 'POST',
  headers: {
    'X-XSRF-TOKEN': csrfToken
  }
});
```

### Gestion des Sessions

- **Durée SSO** : 30 minutes d'inactivité
- **Durée max session** : 10 heures
- **Cookies HttpOnly** : Protection XSS
- **SameSite=Lax** : Protection CSRF

## Logs Utiles

### Activer les logs OAuth2
Dans `application-dev.yml` :
```yaml
logging:
  level:
    org.springframework.security.oauth2: TRACE
```

### Vérifier l'authentification
```bash
# Backend logs
tail -f logs/application.log | grep -i "authentication\|oauth2\|keycloak"
```

## Support

En cas de problème :
1. Exécutez `.\test-keycloak.ps1` pour diagnostiquer
2. Vérifiez les logs du backend
3. Vérifiez que tous les services Docker sont running
4. Consultez ce guide pour la résolution des problèmes courants
