# Correction des Credentials MySQL - RÉSOLU ✅

## Problème Identifié

**Erreur initiale :**
```
Access denied for user 'root'@'172.18.0.1' (using password: YES)
```

**Cause :** Incohérence entre les configurations MySQL

- **MySQL Docker** utilisait : `bdqm/bdqm/bdqm`
- **Fichier .env** spécifiait : `root/Bamako@2209/bank_data_quality`
- **Spring Boot** attendait : `bdqm/bdqm/bdqm`

---

## ✅ Corrections Appliquées

### 1. Fichier `.env` mis à jour

**AVANT :**
```env
DB_USER=root
DB_PASSWORD=Bamako@2209
DB_NAME=bank_data_quality
```

**APRÈS :**
```env
DB_USER=bdqm
DB_PASSWORD=bdqm
DB_NAME=bdqm
```

### 2. Scripts créés

- **`init-docker-mysql.ps1`** - Initialise et vérifie MySQL Docker
- **`start-application.ps1`** - Démarrage automatique complet

### 3. Documentation mise à jour

- **`DEMARRAGE_IMMEDIAT.md`** - Guide de démarrage actualisé
- **`CORRECTION_CREDENTIALS_MYSQL.md`** - Ce fichier

---

## 🚀 Comment Démarrer Maintenant

### Option 1 : Script Automatique (Recommandé)

```powershell
.\start-application.ps1
```

Ce script va :
1. Vérifier Docker, Maven, Node.js
2. Arrêter MySQL local (si présent)
3. Démarrer Docker Compose (MySQL, Keycloak, Redis)
4. Initialiser MySQL Docker
5. Proposer de lancer automatiquement backend + frontend

### Option 2 : Démarrage Manuel

#### Terminal 1 - Services Docker
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
cd ..
.\init-docker-mysql.ps1
```

#### Terminal 2 - Backend Spring Boot
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

#### Terminal 3 - Frontend React
```powershell
npm run dev
```

#### Navigateur
```
http://localhost:5174
admin@bsic.ci / admin123
```

---

## 📊 Configuration Finale

### MySQL Docker
```
Host:     localhost
Port:     3306
Database: bdqm
User:     bdqm
Password: bdqm
```

### Services Actifs
```
✅ MySQL (Docker)    - Port 3306
✅ Keycloak (Docker) - Port 9083
✅ Redis (Docker)    - Port 6379
✅ Spring Boot       - Port 8080
✅ React Frontend    - Port 5174
```

---

## 🔍 Vérification

### Tester la connexion MySQL Docker
```powershell
docker exec bdqm-mysql-1 mysql -u bdqm -pbdqm -e "SELECT VERSION();"
```

### Tester le backend Spring Boot
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/api/actuator/health" -UseBasicParsing
```

### Tester Keycloak
```powershell
.\test-keycloak.ps1
```

---

## 📝 Fichiers Modifiés

1. **`.env`** - Credentials MySQL synchronisés
2. **`init-docker-mysql.ps1`** - Nouveau script d'initialisation
3. **`start-application.ps1`** - Nouveau script de démarrage complet
4. **`DEMARRAGE_IMMEDIAT.md`** - Guide actualisé

---

## ⚠️ Notes Importantes

### MySQL Local vs Docker

Si vous avez un MySQL local sur le port 3306, vous avez 3 options :

1. **Arrêter MySQL local** (recommandé pour développement)
   ```powershell
   Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force
   ```

2. **Changer le port Docker MySQL** (si vous devez garder MySQL local actif)
   - Éditez `backend-java/src/main/docker/mysql.yml`
   - Changez `3306:3306` vers `3307:3306`
   - Mettez à jour `.env` avec `DB_PORT=3307`

3. **Utiliser MySQL local** (sans Docker)
   - Créez la base `bdqm` dans votre MySQL local
   - Configurez les mêmes credentials
   - Démarrez seulement Keycloak et Redis avec Docker

### Sécurité en Production

⚠️ **IMPORTANT** : Les credentials `bdqm/bdqm` sont pour le développement uniquement !

Pour la production :
1. Utilisez des mots de passe forts et uniques
2. Ne commitez JAMAIS `.env` dans Git
3. Utilisez des variables d'environnement ou un gestionnaire de secrets
4. Activez SSL/TLS pour MySQL

---

## 🆘 Dépannage

### Le backend ne démarre toujours pas

```powershell
# 1. Vérifier que MySQL Docker est accessible
docker exec bdqm-mysql-1 mysql -u bdqm -pbdqm -e "SHOW DATABASES;"

# 2. Vérifier la configuration Spring Boot
cd backend-java
cat src/main/resources/application-dev.yml

# 3. Réinitialiser MySQL
.\init-docker-mysql.ps1

# 4. Redémarrer complètement Docker
docker-compose -f backend-java/src/main/docker/services.yml down
docker-compose -f backend-java/src/main/docker/services.yml up -d
```

### Erreur "Connection refused"

Le backend essaie de se connecter trop tôt. Attendez 10-15 secondes que MySQL soit complètement démarré.

```powershell
# Vérifier le health check de MySQL
docker ps --filter "name=mysql"
```

---

## 📚 Documentation Connexe

- **`LISEZ_MOI_EN_PREMIER.md`** - Index de tous les guides
- **`DEMARRAGE_IMMEDIAT.md`** - Démarrage rapide
- **`SOLUTION_PORT_MYSQL.md`** - Résolution conflits de port
- **`GUIDE_AUTHENTIFICATION.md`** - Architecture auth Keycloak

---

## ✅ Checklist de Démarrage

- [ ] Docker Desktop en cours d'exécution
- [ ] Maven installé et dans PATH
- [ ] Node.js/npm installé et dans PATH
- [ ] MySQL local arrêté (ou port Docker changé)
- [ ] Fichier `.env` avec credentials `bdqm/bdqm`
- [ ] Docker Compose démarré (3 conteneurs)
- [ ] MySQL initialisé (`init-docker-mysql.ps1`)
- [ ] Backend Spring Boot démarré (port 8080)
- [ ] Frontend React démarré (port 5174)
- [ ] Connexion réussie avec admin@bsic.ci

---

**Problème résolu ! Vous pouvez maintenant démarrer l'application avec les credentials corrects.** 🎉
