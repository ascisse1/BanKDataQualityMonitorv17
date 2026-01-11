# ⚡ SOLUTION IMMÉDIATE - Port MySQL Occupé

## 🎯 Vous Êtes Ici

```
ERREUR: ports are not available: exposing port TCP 0.0.0.0:3306
bind: Only one usage of each socket address is normally permitted.
```

**Cause :** Le service MySQL80 local occupe le port 3306

---

## 🚀 SOLUTION A : Arrêter MySQL Local (Recommandé)

### ✅ Méthode Rapide : PowerShell Administrateur

**1. Fermer le PowerShell actuel**

**2. Ouvrir PowerShell EN ADMINISTRATEUR**

- Cliquez sur le menu **Démarrer**
- Tapez `PowerShell`
- **Clic droit** sur "Windows PowerShell"
- Sélectionnez **"Exécuter en tant qu'administrateur"**

**3. Exécuter ces commandes**

```powershell
# Aller au projet
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"

# Arrêter MySQL local
Stop-Service -Name MySQL80 -Force

# Démarrer l'application
.\start-application.ps1
```

**C'EST TOUT !** ✅

---

## 🔧 SOLUTION B : Utiliser le Port 3307 (Sans Admin)

Si vous ne pouvez pas obtenir les droits administrateur, utilisez cette solution.

### ✅ Dans votre PowerShell actuel (pas besoin d'admin)

```powershell
.\start-with-port-3307.ps1
```

Ce script va :
1. Configurer MySQL Docker sur le port **3307** (au lieu de 3306)
2. Votre MySQL local (port 3306) peut rester actif
3. Démarrer tous les services
4. Proposer de lancer le backend et frontend

---

## 🎨 SOLUTION C : Script Auto-Admin

Un script qui se relance automatiquement en admin.

```powershell
.\stop-mysql-admin.ps1
```

Ce script va :
1. Détecter qu'il n'est pas admin
2. Se relancer automatiquement en mode admin
3. Arrêter MySQL80
4. Afficher le statut

Puis vous pourrez exécuter :
```powershell
.\start-application.ps1
```

---

## 📊 Comparaison des Solutions

| Solution | Avantages | Inconvénients | Recommandé |
|----------|-----------|---------------|------------|
| **A - PowerShell Admin** | Simple, standard | Nécessite droits admin | ⭐⭐⭐⭐⭐ |
| **B - Port 3307** | Pas besoin d'admin | Port différent (3307) | ⭐⭐⭐⭐ |
| **C - Script Auto** | Automatique | Peut demander confirmation | ⭐⭐⭐ |

---

## 🎯 Méthode Recommandée

**Pour la plupart des utilisateurs :**

1. Ouvrir **PowerShell en ADMINISTRATEUR**
2. Exécuter :
   ```powershell
   cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"
   Stop-Service -Name MySQL80 -Force
   .\start-application.ps1
   ```

**Si vous ne pouvez pas avoir les droits admin :**

```powershell
.\start-with-port-3307.ps1
```

---

## ✅ Vérification

### Vérifier que MySQL local est arrêté

```powershell
Get-Service -Name MySQL80
```

**Résultat attendu :** Status = `Stopped`

### Vérifier que Docker MySQL fonctionne

```powershell
docker ps --filter "name=mysql"
```

**Résultat attendu :** Un conteneur mysql en cours d'exécution

---

## 🔄 Configuration par Solution

### Solution A (Port 3306 standard)
```
MySQL Docker: localhost:3306
Backend Spring Boot: localhost:8080
Frontend React: localhost:5174
```

### Solution B (Port 3307 alternatif)
```
MySQL Docker: localhost:3307
MySQL Local: localhost:3306 (peut rester actif)
Backend Spring Boot: localhost:8080
Frontend React: localhost:5174
```

---

## 💡 Pourquoi Arrêter MySQL Local ?

Pour le développement avec Docker :

✅ **Avantages :**
- Environnement identique pour toute l'équipe
- Configuration version-contrôlée (docker-compose)
- Isolation des données de développement
- Facile à réinitialiser

❌ **Inconvénients MySQL local :**
- Conflit de port avec Docker
- Configuration manuelle différente par machine
- Risque de mélanger données dev/prod

**Recommandation :** Utilisez Docker MySQL pour le développement, gardez MySQL local pour d'autres projets.

---

## 🆘 Toujours Bloqué ?

### Option 1 : Services Windows (Interface graphique)

1. `Win + R` → tapez `services.msc` → Entrée
2. Cherchez "MySQL80"
3. Clic droit → **Arrêter**
4. Retournez à PowerShell et exécutez `.\start-application.ps1`

### Option 2 : Changer le Port MySQL Local

Si vous devez absolument garder MySQL local actif sur 3306 :

1. Utilisez la Solution B (Port 3307)
2. Ou changez le port de votre MySQL local dans `my.ini`

### Option 3 : Utiliser Uniquement MySQL Local

Si vous préférez ne pas utiliser Docker MySQL :

1. Créez la base `bdqm` dans votre MySQL local
2. Configurez les credentials `bdqm/bdqm`
3. Démarrez uniquement Keycloak et Redis avec Docker
4. Modifiez `.env` pour pointer vers MySQL local

---

## 📝 Commandes Rapides par Situation

### Je peux avoir les droits admin
```powershell
# PowerShell EN ADMIN
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"
Stop-Service -Name MySQL80 -Force
.\start-application.ps1
```

### Je ne peux PAS avoir les droits admin
```powershell
# PowerShell normal
.\start-with-port-3307.ps1
```

### Je veux utiliser l'interface graphique
```powershell
# Win + R, puis tapez:
services.msc
# Cherchez MySQL80, clic droit, Arrêter
# Puis dans PowerShell:
.\start-application.ps1
```

---

## 🎉 Après le Démarrage

Une fois les services démarrés :

1. **Backend** : Ouvrez un nouveau terminal
   ```powershell
   cd backend-java
   mvn spring-boot:run "-Dspring-boot.run.profiles=dev"
   ```

2. **Frontend** : Ouvrez un autre terminal
   ```powershell
   npm run dev
   ```

3. **Navigateur** : http://localhost:5174
   - Email: `admin@bsic.ci`
   - Password: `admin123`

---

## 📚 Documentation

- `SOLUTION_ADMIN_REQUIRED.md` - Guide détaillé des droits admin
- `stop-mysql-admin.ps1` - Script auto-admin
- `start-with-port-3307.ps1` - Démarrage port 3307
- `LISEZ_MOI_EN_PREMIER.md` - Index général

---

**Choisissez votre méthode et démarrez l'application !** 🚀

**Solution la plus rapide = PowerShell en Administrateur** ⚡
