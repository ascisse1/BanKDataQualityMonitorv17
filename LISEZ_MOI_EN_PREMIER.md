# 🚀 COMMENCEZ ICI

## Votre Situation Actuelle

Vous avez deux problèmes à résoudre :

1. **Port 3306 occupé** - Un MySQL local empêche le conteneur Docker de démarrer
2. **Backend non démarré** - Le backend Spring Boot doit être lancé

---

## 📖 Quel Guide Utiliser ?

### Pour démarrer MAINTENANT → `DEMARRAGE_MAINTENANT.md`
**6 étapes simples** pour démarrer l'application immédiatement.

**C'est le guide que vous devez suivre en ce moment !**

```powershell
# Ouvrez ce fichier
notepad DEMARRAGE_MAINTENANT.md
```

---

### Si le démarrage échoue → `SOLUTION_PORT_MYSQL.md`
Solutions détaillées pour résoudre le conflit de port MySQL :
- Arrêter MySQL local
- Changer le port Docker vers 3307
- Utiliser votre MySQL existant

---

### Pour comprendre l'authentification → `GUIDE_AUTHENTIFICATION.md`
Architecture complète de l'authentification Keycloak avec le pattern BFF.

---

### Pour un aperçu rapide → `DEMARRAGE_RAPIDE_AUTH.md`
Résumé de la configuration d'authentification et commandes essentielles.

---

## 🛠️ Scripts Utiles

### Diagnostic du conflit MySQL
```powershell
.\fix-mysql-port-conflict.ps1
```

### Test de connexion Keycloak
```powershell
.\test-keycloak.ps1
```

---

## ⚡ Commandes Essentielles

### Démarrage Complet

```powershell
# 1. Arrêter MySQL local (PowerShell ADMIN)
Get-Service | Where-Object { $_.Name -like '*mysql*' } | Stop-Service -Force

# 2. Docker Compose
cd backend-java
docker-compose -f src/main/docker/services.yml up -d

# 3. Backend Spring Boot
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"

# 4. Test (nouveau terminal)
cd ..
.\test-keycloak.ps1

# 5. Frontend
npm run dev
```

### Ouvrir l'Application
http://localhost:5174

### Se Connecter
- **Email :** admin@bsic.ci
- **Mot de passe :** admin123

---

## 📋 Architecture

```
┌─────────────────┐
│  Frontend React │  Port 5174
│  (Vite)         │
└────────┬────────┘
         │ Proxy
         ▼
┌─────────────────┐
│  Spring Boot    │  Port 8080
│  (Backend)      │
└────────┬────────┘
         │
    ┌────┴────┬─────────┬────────┐
    ▼         ▼         ▼        ▼
┌───────┐ ┌─────────┐ ┌──────┐ ┌───────┐
│ MySQL │ │Keycloak │ │Redis │ │Informix│
│ 3306  │ │  9083   │ │ 6379 │ │ (CBS) │
└───────┘ └─────────┘ └──────┘ └───────┘
```

---

## ✅ Checklist de Démarrage

- [ ] MySQL local arrêté
- [ ] Docker Compose démarré (3 conteneurs)
- [ ] Backend Spring Boot démarré
- [ ] Test Keycloak réussi
- [ ] Frontend démarré
- [ ] Connexion réussie

---

## 🆘 Besoin d'Aide ?

1. **Problème de port MySQL** → `SOLUTION_PORT_MYSQL.md`
2. **Problème d'authentification** → `GUIDE_AUTHENTIFICATION.md`
3. **Erreur générale** → Exécutez `.\test-keycloak.ps1`

---

## 📚 Documentation Projet

- `CLAUDE.md` - Instructions projet pour l'IA
- `README.md` - Documentation générale
- `ARCHITECTURE_HYBRIDE.md` - Architecture technique
- Backend : `backend-java/README.md`

---

## 🎯 Prochaines Étapes

Une fois l'application démarrée :

1. **Explorer le Dashboard** - Statistiques de qualité des données
2. **Consulter les Anomalies** - Détection automatique des erreurs
3. **Créer des Tickets** - Workflow de validation "4 Eyes"
4. **Configurer les Règles** - Règles de validation personnalisées
5. **Réconcilier avec CBS** - Vérification contre Informix

---

**Commencez par lire `DEMARRAGE_MAINTENANT.md` pour démarrer l'application !**
