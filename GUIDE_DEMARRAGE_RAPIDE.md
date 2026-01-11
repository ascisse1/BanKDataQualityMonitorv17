# 🚀 Démarrage Immédiat - BSIC Bank Data Quality Monitor v2.1

## ⚡ Démarrage en 3 Commandes

### Option 1: Avec Docker (Recommandé)

```bash
# 1. Démarrer MySQL et les services
docker-compose -f docker-compose.full.yml up -d

# 2. Compiler et démarrer le backend Java (dans un terminal)
cd backend-java && mvn spring-boot:run

# 3. Démarrer le frontend (dans un autre terminal)
npm run dev
```

### Option 2: Windows PowerShell

```powershell
# Une seule commande!
.\start-windows.ps1
```

---

## 🌐 URLs d'Accès

Après démarrage, accédez à:
- **Application**: http://localhost:5174
- **API Backend**: http://localhost:8080
- **Keycloak**: http://localhost:9083
- **Grafana (Monitoring)**: http://localhost:3000

---

## 👤 Utilisateurs de Test

| Rôle | Email | Mot de passe | Permissions |
|------|-------|--------------|-------------|
| **Admin** | admin@bsic.ci | admin123 | Accès complet |
| **Auditeur** | auditor@bsic.ci | auditor123 | Validation 4 yeux |
| **Agence** | ag001@bsic.ci | ag001pass | Gestion anomalies |

---

## 📋 Fonctionnalités Disponibles

### ✅ Nouvellement Implémentées
- **Validation "4 Yeux"** → `/validation`
  - Approbation/refus des corrections
  - Workflow hiérarchique complet
  - Intégration RPA automatique

- **Détection de Doublons** → `/duplicates`
  - Algorithme Levenshtein + Soundex
  - Fusion intelligente de clients
  - Statistiques en temps réel

### ✅ Déjà Disponibles
- Dashboard interactif avec KPIs
- Détection d'anomalies (150+ règles)
- Système de tickets complet
- Conformité FATCA
- Exports Excel/PDF
- Monitoring Prometheus/Grafana

---

## 🗄️ Base de Données MySQL

La base MySQL est automatiquement initialisée avec Docker.

### Contenu:
- Tables Camunda (workflow)
- Tables de données (anomalies, tickets, clients)
- Utilisateurs de démonstration
- Données de test

### Connexion manuelle:
```bash
mysql -h localhost -P 3306 -u bdqm -p
# Mot de passe: bdqm
```

---

## 🐳 Commandes Docker Utiles

```bash
# Voir les logs
docker-compose -f docker-compose.full.yml logs -f

# Arrêter tous les services
docker-compose -f docker-compose.full.yml down

# Redémarrer un service
docker-compose -f docker-compose.full.yml restart mysql

# Supprimer tout et recommencer
docker-compose -f docker-compose.full.yml down -v
docker-compose -f docker-compose.full.yml up -d
```

---

## 📊 Vérification du Démarrage

### 1. Vérifier MySQL
```bash
docker-compose -f docker-compose.full.yml ps
# mysql doit être "healthy"
```

### 2. Vérifier le Backend
```bash
curl http://localhost:8080/actuator/health
# Doit retourner: {"status":"UP"}
```

### 3. Vérifier le Frontend
Ouvrir http://localhost:5174 dans le navigateur

---

## 🔧 Dépannage Rapide

### Problème: Port 3306 déjà utilisé
```bash
# Option 1: Arrêter MySQL local
net stop MySQL80  # Windows
sudo systemctl stop mysql  # Linux

# Option 2: Changer le port dans docker-compose.full.yml
ports:
  - "3307:3306"  # Au lieu de 3306:3306
```

### Problème: Backend ne démarre pas
```bash
# Vérifier que Java 17 est installé
java -version

# Nettoyer et recompiler
cd backend-java
mvn clean install
```

### Problème: Frontend erreur de compilation
```bash
# Réinstaller les dépendances
rm -rf node_modules
npm install
```

---

## 📚 Documentation Complète

Pour plus de détails, consultez:
- **Guide complet**: `CORRECTIONS_ET_AMELIORATIONS.md`
- **Déploiement Windows**: `WINDOWS_SERVER_DEPLOYMENT.md`
- **Cahier des charges**: `ANALYSE_CAHIER_CHARGES_BSIC.md`
- **Architecture**: `README.md`

---

## 🎯 Tester les Nouvelles Fonctionnalités

### 1. Validation "4 Yeux"
```
1. Connectez-vous avec: ag001@bsic.ci / ag001pass
2. Créez un ticket de correction
3. Soumettez pour validation
4. Déconnectez-vous
5. Connectez-vous avec: auditor@bsic.ci / auditor123
6. Allez sur "Validation" → Approuvez ou refusez
```

### 2. Détection de Doublons
```
1. Connectez-vous avec: admin@bsic.ci / admin123
2. Allez sur "Doublons"
3. Cliquez sur "Lancer Détection"
4. Examinez les résultats
5. Confirmez, rejetez ou fusionnez les doublons
```

---

## 🚀 Export vers Windows Server 2016

### Étapes:
1. Créer une archive du projet:
```bash
zip -r bsic-bank-v2.1.zip . -x "node_modules/*" -x "backend-java/target/*" -x ".git/*"
```

2. Transférer sur Windows Server

3. Suivre le guide: `WINDOWS_SERVER_DEPLOYMENT.md`

---

## ✅ Checklist de Démarrage

- [ ] Docker installé et démarré
- [ ] Java 17+ installé
- [ ] Node.js 18+ installé
- [ ] Maven 3.8+ installé
- [ ] Port 3306 disponible (MySQL)
- [ ] Port 5174 disponible (Frontend)
- [ ] Port 8080 disponible (Backend)
- [ ] Services Docker lancés
- [ ] Backend compilé et démarré
- [ ] Frontend démarré
- [ ] Test de connexion réussi

---

## 📞 Besoin d'Aide?

- 📧 Email: support-tech@bsic.ci
- 📖 Documentation: Voir tous les fichiers .md
- 🔍 Logs Backend: `backend-java/logs/application.log`
- 🐛 Logs Docker: `docker-compose logs -f`

---

**Prêt pour la production!** ✅

Version: 2.1.0 | Date: 9 Janvier 2026
