# 🚀 DÉMARREZ ICI - MySQL Local

## ✨ Commande Unique

```powershell
.\start-mysql-local.ps1
```

**Répondez `o` → Attendez 30s → Ouvrez http://localhost:5174**

---

## 🎯 Ce Qui Est Configuré

**Votre demande :**  
> "je dois utiliser le mysql local et non celui de docker"

**✅ Configuration appliquée :**
- MySQL : Votre installation locale (port 3306)
- Docker : Keycloak + Redis uniquement
- Base : `bdqm` (créée automatiquement)

---

## 📋 Prérequis MySQL Local

**Service MySQL doit être actif :**

```powershell
Get-Service -Name MySQL80
```

**Si Status = Stopped :**
```powershell
Start-Service -Name MySQL80
```

**Credentials requis :**
```
User:     root
Password: bdqm
```

**Si votre mot de passe est différent :**
```powershell
notepad .env.mysql-local
# Changez DB_PASSWORD=votre_mot_de_passe
```

---

## 🎬 Démarrage

### Méthode Automatique (Recommandé)

```powershell
.\start-mysql-local.ps1
```

Tapez `o` quand demandé → **TERMINÉ !**

### Méthode Manuelle

**Terminal 1 :**
```powershell
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml up -d
cd ..
```

**Terminal 2 :**
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=local"
```

**Terminal 3 :**
```powershell
npm run dev
```

---

## 🌐 Accès Application

**Frontend :** http://localhost:5174

**Admin :**
- Email: `admin@bsic.ci`
- Password: `admin123`

**Auditeur :**
- Email: `auditor@bsic.ci`
- Password: `auditor123`

---

## ✅ Vérifications

### MySQL local actif ?
```powershell
mysql -u root -pbdqm -e "SHOW DATABASES;"
```

### Docker services actifs ?
```powershell
docker ps --filter "name=bdqm"
```

**Résultat attendu :** 2 conteneurs (Keycloak + Redis)

### Backend accessible ?
```powershell
curl http://localhost:8080/actuator/health
```

---

## 🆘 Problèmes Courants

### "Access denied for user 'root'"

Mot de passe incorrect.

```powershell
# Option 1 : Changer le mot de passe MySQL
mysql -u root -p
ALTER USER 'root'@'localhost' IDENTIFIED BY 'bdqm';
FLUSH PRIVILEGES;
EXIT;

# Option 2 : Modifier la config
notepad .env.mysql-local
# Changez DB_PASSWORD
```

### "Service MySQL80 introuvable"

MySQL pas installé ou autre nom.

```powershell
Get-Service | Where-Object { $_.Name -like '*mysql*' }
```

### Port 8080 déjà utilisé

```powershell
Get-NetTCPConnection -LocalPort 8080
# Arrêtez l'application qui utilise ce port
```

---

## 📚 Documentation

| Besoin | Fichier |
|--------|---------|
| **Guide express** | `UTILISER_MYSQL_LOCAL.md` |
| **Guide détaillé** | `MYSQL_LOCAL_SETUP.md` |
| **Comparer les options** | `CHOISIR_CONFIG_MYSQL.md` |
| **Dépannage complet** | `SOLUTION_IMMEDIATE.md` |

---

## 🏗️ Architecture Active

```
┌──────────────────┐
│  Frontend React  │
│   localhost:5174 │
└────────┬─────────┘
         ↓
┌─────────────────────┐
│ Backend Spring Boot │
│   localhost:8080    │
└──────┬──────────────┘
       ↓
┌──────┴────────────────────┐
│                           │
▼                           ▼
┌─────────────┐    ┌────────────────┐
│ MySQL LOCAL │    │ Docker         │
│ port 3306   │    │ • Keycloak     │
│             │    │ • Redis        │
└─────────────┘    └────────────────┘
```

---

## 🔄 Arrêter l'Application

```powershell
# Arrêter Docker
cd backend-java
docker-compose -f src/main/docker/services-sans-mysql.yml down

# Arrêter backend/frontend : Ctrl+C dans leurs terminaux
```

---

## 🎯 Commandes Essentielles

```powershell
# Démarrer tout
.\start-mysql-local.ps1

# Voir tables MySQL
mysql -u root -pbdqm bdqm -e "SHOW TABLES;"

# Voir conteneurs Docker
docker ps

# Logs backend (si erreur)
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=local"

# Logs frontend (si erreur)
npm run dev
```

---

## ✨ En Résumé

**1. Prérequis :**
- MySQL local installé et démarré
- Credentials: root / bdqm

**2. Démarrer :**
```powershell
.\start-mysql-local.ps1
```

**3. Accéder :**
```
http://localhost:5174
admin@bsic.ci / admin123
```

**C'EST TOUT !** 🎉

---

**Lancez maintenant :**

```powershell
.\start-mysql-local.ps1
```
