# Architecture et Guide de Dépannage

## 🏗️ Architecture de l'Application

### Vue d'ensemble

```
┌──────────────────────────────────────────────────────────────────┐
│                         UTILISATEURS                              │
│          (Admin, Auditeur, Utilisateurs d'Agence)                │
└────────────────────────────┬─────────────────────────────────────┘
                             │
                             │ HTTPS/HTTP
                             │
┌────────────────────────────▼─────────────────────────────────────┐
│                    FRONTEND - React + Vite                        │
│                      Port: 5174                                   │
├──────────────────────────────────────────────────────────────────┤
│  • Interface utilisateur (UI/UX)                                 │
│  • Gestion de l'état (Zustand)                                   │
│  • Visualisations (ApexCharts, Recharts)                         │
│  • Authentification JWT (stockage local)                         │
│  • Communication HTTP/REST avec le backend                       │
└────────────────────────────┬─────────────────────────────────────┘
                             │
                             │ REST API (JSON)
                             │ Authorization: Bearer <JWT>
                             │
┌────────────────────────────▼─────────────────────────────────────┐
│              BACKEND - Spring Boot Java                          │
│                      Port: 8080                                  │
├──────────────────────────────────────────────────────────────────┤
│  • API REST Controllers                                          │
│  • Authentification JWT (génération et validation)              │
│  • Logique métier (Services)                                    │
│  • Validation des données                                       │
│  • Gestion des workflows (Camunda BPMN)                         │
│  • Connexions multi-bases de données                            │
│  • Scheduler (jobs automatiques)                                │
│  • Cache Redis (optionnel)                                      │
└─────┬──────────────┬──────────────┬─────────────────────────────┘
      │              │              │
      │              │              │
      ▼              ▼              ▼
┌──────────┐  ┌────────────┐  ┌──────────────┐
│  MySQL   │  │  Informix  │  │  Supabase    │
│  Port:   │  │  IP:       │  │  (Cloud)     │
│  3306    │  │  10.3.0.66 │  │  Optionnel   │
├──────────┤  │  Port: 1526│  └──────────────┘
│ Stockage │  ├────────────┤
│ Metadata:│  │ Source de  │
│          │  │ données    │
│ • Users  │  │ principale:│
│ • Roles  │  │            │
│ • Tickets│  │ • Clients  │
│ • Config │  │ • Comptes  │
│ • Logs   │  │ • Trans.   │
│ • KPI    │  │ • Anomalies│
└──────────┘  └────────────┘
```

---

## 🔄 Flux de Données

### 1. Authentification

```
Frontend                Backend               MySQL
   │                       │                    │
   │─── POST /api/auth/login ──→               │
   │    {username, password}                    │
   │                       │                    │
   │                       │───── SELECT user ──→
   │                       │←─── User data ─────┤
   │                       │                    │
   │                       │─── Valide password │
   │                       │─── Génère JWT      │
   │                       │                    │
   │←─── {token, user} ────┤                    │
   │                       │                    │
   │─── Stocke JWT         │                    │
   │    dans localStorage  │                    │
```

### 2. Récupération des Anomalies

```
Frontend                Backend               Informix
   │                       │                    │
   │─── GET /api/anomalies/individual ──→      │
   │    Headers:                                │
   │    Authorization: Bearer <JWT>            │
   │                       │                    │
   │                       │─── Valide JWT      │
   │                       │─── Vérifie rôle    │
   │                       │                    │
   │                       │─── SELECT anomalies ──→
   │                       │    FROM client_table   │
   │                       │    WHERE conditions    │
   │                       │←─── Résultats ─────────┤
   │                       │                        │
   │                       │─── Applique filtres    │
   │                       │    (agence si USER)    │
   │                       │                        │
   │←─── {data, total} ────┤                        │
   │                       │                        │
   │─── Affiche dans UI    │                        │
```

### 3. Correction d'une Anomalie

```
Frontend           Backend           MySQL         Informix
   │                  │                 │              │
   │─ PUT /api/anomalies/{id}/correct ─→│             │
   │  {newValue, comment}               │              │
   │                  │                 │              │
   │                  │─── Valide JWT   │              │
   │                  │─── Vérifie perm │              │
   │                  │                 │              │
   │                  │─── INSERT correction_history ──→
   │                  │←─── OK ─────────┤              │
   │                  │                 │              │
   │                  │─── UPDATE anomalie (statut) ───→
   │                  │←─── OK ────────────────────────┤
   │                  │                                │
   │                  │─── Log action ──→              │
   │                  │                 │              │
   │←─── Success ─────┤                 │              │
   │                  │                 │              │
   │─ Notification    │                 │              │
   │  "Correction     │                 │              │
   │   enregistrée"   │                 │              │
```

---

## 🔧 Guide de Dépannage Avancé

### Problème 1 : Backend ne démarre pas

#### Symptôme
```
Error: Could not create connection to database server
```

#### Diagnostic
```bash
# 1. Vérifier Java
java -version
# Doit afficher : openjdk version "17" ou supérieur

# 2. Vérifier MySQL
mysql -u root -p
# Entrer le mot de passe : Bamako@2209
SHOW DATABASES;
# Vérifier que bank_data_quality existe

# 3. Vérifier le port 8080
netstat -ano | findstr :8080
# Si occupé, tuer le processus ou changer le port
```

#### Solution
```bash
# Option 1 : Recréer la base de données
mysql -u root -p
DROP DATABASE IF EXISTS bank_data_quality;
CREATE DATABASE bank_data_quality;
EXIT;

# Réexécuter les scripts
npm run setup:mysql
npm run seed:mysql

# Option 2 : Changer le port dans application.yml
server:
  port: 8081
# Et dans .env
VITE_API_BASE_URL=http://localhost:8081
```

---

### Problème 2 : Connexion Informix échoue

#### Symptôme
```
Unable to connect to Informix database
Connection refused
```

#### Diagnostic
```bash
# 1. Vérifier la connectivité réseau
ping 10.3.0.66
# Doit répondre

# 2. Vérifier le port
telnet 10.3.0.66 1526
# Doit se connecter

# 3. Vérifier les credentials dans application.yml
spring:
  datasource:
    informix:
      url: jdbc:informix-sqli://10.3.0.66:1526/bdmsa:INFORMIXSERVER=ol_bdmsa
      username: bank
      password: bank
```

#### Solution

**Si le réseau est OK mais connexion échoue :**

1. Vérifiez le driver JDBC Informix :
   ```bash
   cd backend-java/lib
   ls -l *informix*.jar
   # Le fichier doit exister
   ```

2. Vérifiez la configuration du serveur Informix :
   - INFORMIXSERVER doit être exactement `ol_bdmsa`
   - Le port doit être `1526`
   - La base doit être `bdmsa`

3. Testez la connexion manuellement :
   ```bash
   cd backend-java
   mvn exec:java -Dexec.mainClass="com.bsic.dataqualitybackend.TestInformixConnection"
   ```

**Si le réseau n'est pas accessible :**

1. Vérifiez le VPN si nécessaire
2. Vérifiez le pare-feu
3. Contactez l'équipe infrastructure

---

### Problème 3 : Frontend affiche des données fictives

#### Symptôme
- Les anomalies affichées sont toujours les mêmes
- Les noms de clients sont génériques (CLIENT001, CLIENT002)
- Aucune donnée ne change

#### Diagnostic

Ouvrez la console développeur (F12) :
```javascript
// Vérifier les appels API
// Onglet Network → Filter: XHR
// Cherchez les appels vers http://localhost:8080/api/

// Si vous voyez "Mode démo activé" dans les logs :
// Le backend n'est pas accessible
```

#### Solution

**Étape 1 : Vérifier que le backend est démarré**
```bash
curl http://localhost:8080/api/health
# Doit retourner : {"status":"UP"}
```

**Étape 2 : Vérifier l'authentification**
```javascript
// Console navigateur (F12)
localStorage.getItem('auth_token')
// Doit retourner un token JWT, pas null
```

**Étape 3 : Se reconnecter**
1. Déconnectez-vous
2. Videz le cache : Ctrl+Shift+Delete
3. Reconnectez-vous avec admin/admin123
4. Rechargez la page : Ctrl+F5

**Étape 4 : Vérifier les CORS**
Si erreur CORS dans la console :
```java
// backend-java/src/main/java/.../config/CorsConfig.java
// Vérifier que :
@CrossOrigin(origins = "*")
```

---

### Problème 4 : Erreur 401 Unauthorized

#### Symptôme
```
API Error (401): Unauthorized
Full authentication is required to access this resource
```

#### Causes possibles
1. Vous n'êtes pas connecté
2. Le token JWT a expiré
3. Le token est invalide

#### Diagnostic
```javascript
// Console navigateur (F12)
localStorage.getItem('auth_token')
// Si null → pas connecté
// Si existe → vérifier l'expiration
```

Pour décoder le JWT :
```javascript
// Console navigateur
const token = localStorage.getItem('auth_token');
const payload = JSON.parse(atob(token.split('.')[1]));
console.log('Token expire le:', new Date(payload.exp * 1000));
```

#### Solution

**Solution 1 : Reconnectez-vous**
```
1. Allez sur /login
2. Entrez vos credentials
3. Le nouveau token sera stocké automatiquement
```

**Solution 2 : Augmenter la durée du token**
```env
# Dans .env
JWT_EXPIRES_IN=48h
# Redémarrez le backend
```

**Solution 3 : Vider le cache et reconnectez**
```javascript
// Console navigateur
localStorage.clear();
// Puis reconnectez-vous
```

---

### Problème 5 : Performances lentes

#### Symptôme
- Les tableaux mettent >5 secondes à charger
- Les filtres sont lents
- L'application freeze

#### Diagnostic

**Vérifier les logs backend :**
```bash
tail -f backend-java/logs/application.log | grep "took"
# Cherchez les requêtes SQL lentes (> 1000ms)
```

**Vérifier les requêtes réseau :**
```
F12 → Network → Filter: XHR
Trier par "Time"
Identifier les requêtes lentes
```

#### Solution

**Solution 1 : Activer la pagination**
```javascript
// Vérifier que la pagination est activée
// Les requêtes doivent avoir ?page=0&size=100
```

**Solution 2 : Ajouter des index MySQL**
```sql
-- Connectez-vous à MySQL
mysql -u root -p bank_data_quality

-- Vérifier les index existants
SHOW INDEX FROM anomalies;

-- Ajouter des index si manquants
CREATE INDEX idx_status ON anomalies(status);
CREATE INDEX idx_agency ON anomalies(agency_code);
CREATE INDEX idx_created ON anomalies(created_at);
```

**Solution 3 : Activer le cache Redis**
```yaml
# application.yml
spring:
  redis:
    host: localhost
    port: 6379
  cache:
    type: redis
```

**Solution 4 : Augmenter la mémoire Java**
```bash
# Démarrer avec plus de mémoire
cd backend-java
mvn spring-boot:run -Dspring-boot.run.jvmArguments="-Xmx2048m -Xms512m"
```

---

### Problème 6 : Exports échouent

#### Symptôme
```
Failed to generate Excel file
OutOfMemoryError
```

#### Diagnostic
```bash
# Vérifier la taille des données à exporter
# Dans les logs backend, cherchez :
grep "Exporting" backend-java/logs/application.log
```

#### Solution

**Solution 1 : Limiter le nombre de lignes**
```javascript
// Dans le frontend
const MAX_EXPORT_ROWS = 10000;
// N'exporter que les données filtrées actuelles
```

**Solution 2 : Exporter par lots**
```java
// Backend : Implémenter un export en streaming
@GetMapping("/export")
public void export(HttpServletResponse response) {
    response.setContentType("application/vnd.ms-excel");
    // Écrire par lots de 1000 lignes
}
```

**Solution 3 : Augmenter la mémoire**
```bash
export MAVEN_OPTS="-Xmx2048m"
mvn spring-boot:run
```

---

### Problème 7 : Les graphiques ne s'affichent pas

#### Symptôme
- Emplacements vides à la place des graphiques
- Erreur JavaScript dans la console

#### Diagnostic
```javascript
// Console navigateur (F12)
// Cherchez les erreurs liées à ApexCharts ou Recharts
```

#### Solution

**Solution 1 : Réinstaller les dépendances**
```bash
rm -rf node_modules package-lock.json
npm cache clean --force
npm install
```

**Solution 2 : Vérifier les données**
```javascript
// Les graphiques nécessitent des données au bon format
// Vérifier dans la console que les données existent
console.log('Chart data:', chartData);
```

**Solution 3 : Vérifier les imports**
```javascript
// Doit être :
import Chart from 'react-apexcharts';
// Pas :
import { Chart } from 'react-apexcharts';
```

---

## 🔍 Checklist de diagnostic

Lorsqu'un problème survient, suivez cette checklist :

### 1. Services de base
- [ ] MySQL est démarré (port 3306)
- [ ] Informix est accessible (10.3.0.66:1526)
- [ ] Backend Java est démarré (port 8080)
- [ ] Frontend React est démarré (port 5174)

### 2. Connectivité
- [ ] Backend répond : http://localhost:8080/api/health
- [ ] Frontend accessible : http://localhost:5174
- [ ] Aucune erreur CORS dans la console
- [ ] JWT token présent dans localStorage

### 3. Données
- [ ] Base MySQL contient des données
- [ ] Informix est accessible depuis le backend
- [ ] Les requêtes API retournent des données réelles
- [ ] Les graphiques affichent des données

### 4. Authentification
- [ ] Connexion fonctionne
- [ ] Token JWT valide
- [ ] Permissions correctes par rôle
- [ ] Session n'expire pas trop vite

### 5. Performance
- [ ] Chargement < 3 secondes
- [ ] Pagination fonctionne
- [ ] Filtres réactifs < 2 secondes
- [ ] Exports fonctionnent

---

## 📊 Monitoring

### Logs à surveiller

**Backend Java :**
```bash
# Logs applicatifs
tail -f backend-java/logs/application.log

# Erreurs uniquement
tail -f backend-java/logs/application.log | grep ERROR

# Requêtes SQL lentes
tail -f backend-java/logs/application.log | grep "took.*[5-9][0-9][0-9][0-9]ms"
```

**Frontend :**
```
F12 → Console
Filtrer par : Errors, Warnings
```

### Métriques à surveiller

**Backend (Spring Boot Actuator) :**
```
http://localhost:8080/actuator/health
http://localhost:8080/actuator/metrics
http://localhost:8080/actuator/metrics/jvm.memory.used
http://localhost:8080/actuator/metrics/http.server.requests
```

**Base de données :**
```sql
-- Connexions actives
SHOW PROCESSLIST;

-- Taille des tables
SELECT
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS 'Size (MB)'
FROM information_schema.TABLES
WHERE table_schema = 'bank_data_quality'
ORDER BY (data_length + index_length) DESC;

-- Requêtes lentes
SHOW VARIABLES LIKE 'slow_query%';
```

---

## 🆘 Support d'urgence

### En cas de problème critique

1. **Sauvegarder les logs**
   ```bash
   cp backend-java/logs/application.log logs_backup_$(date +%Y%m%d_%H%M%S).log
   ```

2. **Redémarrer les services**
   ```bash
   # Arrêter tout
   Ctrl+C (backend)
   Ctrl+C (frontend)

   # Redémarrer MySQL si nécessaire
   net start MySQL80

   # Redémarrer l'application
   cd backend-java && mvn spring-boot:run &
   cd .. && npm run dev
   ```

3. **Revenir à un état stable**
   ```bash
   git status
   git stash  # Sauvegarder les changements
   git checkout main  # Revenir à la branche principale
   ```

4. **Restaurer la base de données**
   ```bash
   # Sauvegarder d'abord
   mysqldump -u root -p bank_data_quality > backup.sql

   # Restaurer
   mysql -u root -p bank_data_quality < backup.sql
   ```

---

## 📞 Contacts Support

- **Documentation** : Voir README.md, GUIDE_DEMARRAGE.md, GUIDE_TESTS.md
- **Logs Backend** : `backend-java/logs/application.log`
- **Logs Frontend** : Console navigateur (F12)
- **API Documentation** : http://localhost:8080/swagger-ui.html (si activé)

---

## 🔐 Sécurité

### Changements importants avant production

1. **Changer JWT_SECRET**
   ```env
   JWT_SECRET=<générer_une_clé_forte_aléatoire>
   ```

2. **Changer les mots de passe par défaut**
   ```sql
   UPDATE users SET password = '<nouveau_hash_bcrypt>' WHERE username = 'admin';
   ```

3. **Configurer HTTPS**
   ```yaml
   server:
     ssl:
       enabled: true
       key-store: classpath:keystore.p12
       key-store-password: changeit
   ```

4. **Restreindre CORS**
   ```java
   @CrossOrigin(origins = "https://votre-domaine.com")
   ```

5. **Activer les logs d'audit**
   ```yaml
   logging:
     level:
       com.bsic: INFO
     file:
       name: logs/audit.log
   ```

---

**Ce guide couvre les problèmes les plus courants. Pour des cas spécifiques, consultez les logs détaillés.**
