# Démarrage Rapide - Version Finale ✅

## 🎯 Problèmes Résolus

✅ Conflit port MySQL 3306  
✅ Credentials MySQL synchronisés  
✅ Configuration Docker correcte  
✅ Scripts de démarrage créés

---

## ⚡ Démarrage en 3 Commandes

```powershell
# 1. Démarrer tout automatiquement
.\start-application.ps1

# 2. Attendre 30 secondes

# 3. Ouvrir le navigateur
Start-Process "http://localhost:5174"
```

**Connexion :** admin@bsic.ci / admin123

---

## 🔍 Vérifier le Statut

```powershell
.\status.ps1
```

Ce script affiche :
- État de Docker
- Services actifs (MySQL, Keycloak, Redis)
- Ports utilisés
- Configuration
- Recommandations

---

## 🛠️ Scripts Disponibles

| Script | Description |
|--------|-------------|
| `status.ps1` | Vérifier l'état actuel |
| `start-application.ps1` | Démarrage automatique complet |
| `init-docker-mysql.ps1` | Initialiser MySQL Docker |
| `test-keycloak.ps1` | Tester l'authentification |
| `fix-mysql-port-conflict.ps1` | Diagnostiquer conflits de port |

---

## 📚 Documentation

| Fichier | Contenu |
|---------|---------|
| `LISEZ_MOI_EN_PREMIER.md` | Index général |
| `DEMARRAGE_IMMEDIAT.md` | Guide 5 étapes |
| `STATUS_CORRECTION.md` | Résumé des corrections |
| `CORRECTION_CREDENTIALS_MYSQL.md` | Détails credentials |
| `SOLUTION_PORT_MYSQL.md` | Solutions conflits |
| `GUIDE_AUTHENTIFICATION.md` | Architecture auth |

---

## ⚙️ Configuration MySQL

```
Host:     localhost
Port:     3306
Database: bdqm
User:     bdqm
Password: bdqm
```

**Note :** Ces credentials sont maintenant synchronisés dans :
- `.env`
- `application-dev.yml`
- `mysql.yml` (Docker)

---

## 🚀 Démarrage Manuel

Si vous préférez démarrer manuellement :

### Terminal 1 - Services Docker
```powershell
cd backend-java
docker-compose -f src/main/docker/services.yml up -d
cd ..
.\init-docker-mysql.ps1
```

### Terminal 2 - Backend
```powershell
cd backend-java
mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
```

### Terminal 3 - Frontend
```powershell
npm run dev
```

---

## ✅ Checklist

- [ ] Exécuter `.\start-application.ps1`
- [ ] Attendre que tout démarre (~30s)
- [ ] Vérifier avec `.\status.ps1`
- [ ] Tester avec `.\test-keycloak.ps1`
- [ ] Ouvrir http://localhost:5174
- [ ] Se connecter (admin@bsic.ci / admin123)

---

## 🆘 Aide

### Commandes Utiles

```powershell
# Statut général
.\status.ps1

# Test authentification
.\test-keycloak.ps1

# Logs Docker
docker-compose -f backend-java/src/main/docker/services.yml logs -f

# Redémarrer tout
docker-compose -f backend-java/src/main/docker/services.yml restart
```

### En cas de problème

1. Vérifier Docker Desktop est actif
2. Exécuter `.\status.ps1` pour voir l'état
3. Consulter `LISEZ_MOI_EN_PREMIER.md`
4. Relancer `.\start-application.ps1`

---

## 🎉 C'est Prêt !

**Tout est configuré et prêt à fonctionner.**

Exécutez simplement :
```powershell
.\start-application.ps1
```

Puis ouvrez http://localhost:5174

**Bon développement !** 🚀
