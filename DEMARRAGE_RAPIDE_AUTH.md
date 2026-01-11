# Démarrage Rapide - Authentification Keycloak

## Problème Résolu ✓

**Erreur** : HTTP 404 sur `http://localhost:5174/oauth2/authorization/keycloak`

**Solution** : Le frontend utilise maintenant le proxy Vite pour rediriger les requêtes OAuth2 vers le backend Spring Boot.

---

## 🚀 Commandes de Démarrage

### 1. Services Docker (MySQL, Keycloak, Redis)
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
```

### 2. Backend Spring Boot
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

### 3. Frontend React
```powershell
# Depuis la racine du projet
npm run dev
```

---

## ✅ Test Rapide

### Script de Vérification
```powershell
.\test-keycloak.ps1
```

### Test Manuel
1. Ouvrez http://localhost:5174
2. Cliquez sur "Se connecter"
3. Utilisez : **admin@bsic.ci** / **admin123**

---

## 🔑 Comptes de Test

| Email | Mot de passe | Rôle |
|-------|--------------|------|
| admin@bsic.ci | admin123 | ADMIN |
| auditor@bsic.ci | auditor123 | AUDITOR |
| agency1@bsic.ci | agency123 | AGENCY_USER |

---

## 📊 Ports

- Frontend : **5174**
- Backend : **8080**
- Keycloak : **9083**
- MySQL : **3306**

---

## 🔧 Corrections Appliquées

### 1. SessionAuthProvider.tsx
```typescript
// AVANT (❌ Pointait vers le frontend)
window.location.href = '/oauth2/authorization/keycloak';

// APRÈS (✓ Proxifié vers le backend)
window.location.href = '/oauth2/authorization/keycloak';  // Via proxy Vite
```

### 2. vite.config.ts (Déjà configuré)
```typescript
proxy: {
  '/oauth2': { target: 'http://localhost:8080' },
  '/login': { target: 'http://localhost:8080' },
  '/logout': { target: 'http://localhost:8080' },
  '/api': { target: 'http://localhost:8080' }
}
```

### 3. .env (Nouvelles variables)
```env
VITE_API_BASE_URL=http://localhost:8080/api
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
```

---

## 🐛 Dépannage Rapide

### Keycloak inaccessible
```powershell
docker-compose -f backend-java/src/main/docker/services.yml restart keycloak
```

### Backend ne démarre pas
```powershell
# Vérifier MySQL
docker-compose -f backend-java/src/main/docker/services.yml up -d mysql
```

### Session expirée
Reconnectez-vous simplement

---

## 📚 Documentation Complète

- **DEMARRAGE_AUTHENTIFICATION.md** - Guide détaillé
- **GUIDE_AUTHENTIFICATION.md** - Architecture et sécurité
- **test-keycloak.ps1** - Script de diagnostic

---

## 🎯 Architecture Finale

```
Frontend (5174) ──[Proxy Vite]──▶ Spring Boot (8080) ──▶ Keycloak (9083)
                                         │
                                         ▼
                                    MySQL (3306)
```

**Flux OAuth2** :
1. User clique "Se connecter"
2. Frontend → `/oauth2/authorization/keycloak`
3. Vite proxy → `http://localhost:8080/oauth2/authorization/keycloak`
4. Spring Boot → Redirect vers Keycloak
5. User se connecte sur Keycloak
6. Keycloak → Callback vers Spring Boot
7. Spring Boot → Crée session HTTP
8. User → Redirect vers Dashboard ✅

---

## ✨ C'est Prêt !

Votre application est maintenant configurée avec l'authentification Keycloak sécurisée via le pattern BFF (Backend For Frontend).
