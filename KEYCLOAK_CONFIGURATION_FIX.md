# Guide de Correction de la Configuration Keycloak

## Diagnostic du Problème

### Configuration Actuelle
L'application utilise le **pattern BFF (Backend For Frontend)** avec authentification OAuth2 :
- **Frontend** → Utilise des sessions HTTP (pas de connexion directe à Keycloak)
- **Backend Spring Boot** → Gère l'authentification OAuth2 avec Keycloak
- **Client OAuth2** : `bdqm-backend` avec le secret `mM84Od4Uy10A0HImckJq4ARj29SLOPvp`

### Problème Identifié
Vous mentionnez un client avec l'ID `5c295fd5-844d-4a9f-a70e-aed09db78e64` et le secret `YHmGpVpQEXlIofjgMONpmbGOOg9VuUgy` qui **NE CORRESPONDENT PAS** à la configuration attendue.

## Configuration Correcte

### 1. Configuration Backend (application.yml)
```yaml
spring:
  security:
    oauth2:
      client:
        provider:
          keycloak:
            issuer-uri: http://localhost:9083/realms/bsic-bank
        registration:
          keycloak:
            client-id: bdqm-backend
            client-secret: mM84Od4Uy10A0HImckJq4ARj29SLOPvp
```

### 2. Configuration Keycloak - Realm `bsic-bank`

Le client `bdqm-backend` doit avoir :
- **Client ID** : `bdqm-backend`
- **Client Secret** : `mM84Od4Uy10A0HImckJq4ARj29SLOPvp`
- **Client Authentication** : ON
- **Authorization** : OFF
- **Standard Flow** : Enabled
- **Direct Access Grants** : Enabled
- **Valid Redirect URIs** :
  - `http://localhost:8080/*`
  - `http://localhost:8080/login/oauth2/code/*`
  - `http://localhost:5174/*`
- **Valid Post Logout Redirect URIs** :
  - `http://localhost:8080/*`
  - `http://localhost:5174/*`
- **Web Origins** :
  - `http://localhost:8080`
  - `http://localhost:5174`

### 3. Utilisateurs du Realm

Les utilisateurs par défaut :
```
admin@bsic.ci / admin123 (Role: ADMIN)
auditor@bsic.ci / auditor123 (Role: AUDITOR)
agency1@bsic.ci / agency123 (Role: AGENCY_USER)
```

## Solution : Réinitialiser Keycloak

### Étape 1 : Arrêter et Nettoyer Keycloak
```bash
cd backend-java/src/main/docker
docker compose -f keycloak.yml down -v
```

### Étape 2 : Vérifier le Realm Config
Le fichier `backend-java/src/main/docker/realm-config/bsic-bank-realm.json` contient la configuration correcte du realm avec le client `bdqm-backend`.

### Étape 3 : Redémarrer Keycloak avec Import
```bash
cd backend-java/src/main/docker
docker compose -f keycloak.yml up -d
```

### Étape 4 : Vérifier que Keycloak est démarré
```bash
# Attendre que Keycloak soit prêt (peut prendre 1-2 minutes)
docker compose -f keycloak.yml logs -f keycloak

# Vérifier la santé
curl http://localhost:9083/health
```

### Étape 5 : Accéder à l'Admin Console Keycloak
```
URL: http://localhost:9083/admin
Username: admin
Password: admin
```

### Étape 6 : Vérifier la Configuration du Client

1. Allez dans **Clients** → Recherchez `bdqm-backend`
2. Vérifiez :
   - **Settings** :
     - Client authentication : ON
     - Standard flow : Enabled
     - Direct access grants : Enabled
   - **Credentials** :
     - Client secret : `mM84Od4Uy10A0HImckJq4ARj29SLOPvp`
   - **Valid Redirect URIs** :
     - `http://localhost:8080/*`
     - `http://localhost:8080/login/oauth2/code/*`
     - `http://localhost:5174/*`

### Étape 7 : Démarrer le Backend Spring Boot
```bash
cd backend-java
mvn spring-boot:run
```

### Étape 8 : Tester l'Authentification
```bash
# Le backend doit être accessible
curl http://localhost:8080/actuator/health

# Accéder au frontend
http://localhost:5174

# Le login doit rediriger vers Keycloak
```

## Diagnostic des Erreurs Courantes

### Erreur : "Client not found"
**Cause** : Le client `bdqm-backend` n'existe pas dans Keycloak
**Solution** : Réimporter le realm avec `docker compose -f keycloak.yml up --force-recreate`

### Erreur : "Invalid client credentials"
**Cause** : Le client secret ne correspond pas
**Solution** :
1. Dans Keycloak Admin Console → Clients → bdqm-backend → Credentials
2. Vérifier/Régénérer le secret : `mM84Od4Uy10A0HImckJq4ARj29SLOPvp`
3. Mettre à jour `backend-java/src/main/resources/application.yml` si nécessaire

### Erreur : "Invalid redirect URI"
**Cause** : L'URI de redirection n'est pas autorisée
**Solution** : Ajouter l'URI dans Keycloak → Clients → bdqm-backend → Settings → Valid Redirect URIs

### Erreur : "Connection refused - localhost:9083"
**Cause** : Keycloak n'est pas démarré
**Solution** :
```bash
cd backend-java/src/main/docker
docker compose -f keycloak.yml up -d
```

## Variables d'Environnement

Vérifiez que ces variables sont correctement définies dans `.env` ou votre environnement :

```bash
# Backend Java
KEYCLOAK_ISSUER_URI=http://localhost:9083/realms/bsic-bank
KEYCLOAK_AUTH_SERVER_URL=http://localhost:9083
KEYCLOAK_REALM=bsic-bank
KEYCLOAK_CLIENT_ID=bdqm-backend
KEYCLOAK_CLIENT_SECRET=mM84Od4Uy10A0HImckJq4ARj29SLOPvp

# Frontend (optionnel - utilisé seulement pour l'affichage)
VITE_KEYCLOAK_URL=http://localhost:9083
VITE_KEYCLOAK_REALM=bsic-bank
```

## Test de Connexion Complet

### 1. Démarrer l'infrastructure
```bash
# Terminal 1 - Keycloak
cd backend-java/src/main/docker
docker compose -f keycloak.yml up

# Terminal 2 - Backend
cd backend-java
mvn spring-boot:run

# Terminal 3 - Frontend
npm run dev
```

### 2. Tester le flux d'authentification
1. Ouvrir http://localhost:5174
2. Cliquer sur "Se connecter"
3. Devrait rediriger vers http://localhost:9083/realms/bsic-bank/protocol/openid-connect/auth
4. Se connecter avec admin@bsic.ci / admin123
5. Devrait rediriger vers http://localhost:5174/dashboard

### 3. Vérifier les logs
```bash
# Logs Keycloak
docker compose -f keycloak.yml logs -f

# Logs Backend
tail -f backend-java/logs/application.log

# Logs Frontend
# Dans la console du navigateur (F12)
```

## Logs à Fournir en Cas de Problème

Si le problème persiste, fournissez ces logs :

1. **Logs Keycloak** :
```bash
docker compose -f backend-java/src/main/docker/keycloak.yml logs --tail=100
```

2. **Logs Backend** :
```bash
cat backend-java/logs/application.log | tail -100
```

3. **Console navigateur** : F12 → Onglet Console → Copier les erreurs

4. **Network Tab** : F12 → Onglet Network → Copier la requête qui échoue

## Client Mentionné (5c295fd5-844d-4a9f-a70e-aed09db78e64)

Ce client UUID ne fait PAS partie de la configuration standard. Si vous l'avez créé manuellement dans Keycloak :

1. **Supprimez-le** : Il n'est pas nécessaire pour cette application
2. **Utilisez uniquement** `bdqm-backend` pour le backend
3. **Le frontend** n'a pas besoin de client séparé (pattern BFF)

## Architecture d'Authentification

```
┌─────────────┐         ┌──────────────┐         ┌──────────┐
│   Browser   │────────▶│ Spring Boot  │────────▶│ Keycloak │
│  (Frontend) │         │   (Backend)  │         │          │
└─────────────┘         └──────────────┘         └──────────┘
      │                         │                      │
      │    Session Cookie       │    OAuth2 Token     │
      │◀────────────────────────│◀────────────────────│
      │                         │                      │
      │    HTTP Requests        │                      │
      │    (with cookie)        │                      │
      │────────────────────────▶│                      │
```

**Points clés** :
- Le frontend utilise des **sessions HTTP** (pas de JWT côté client)
- Le backend gère l'**OAuth2 flow** avec Keycloak
- Un **seul client** OAuth2 nécessaire : `bdqm-backend`
