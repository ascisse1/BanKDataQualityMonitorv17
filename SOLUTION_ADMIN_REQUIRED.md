# Solution : Droits Administrateur Requis

## Problème Actuel

```
AVERTISSEMENT : Impossible d'arrêter MySQL (nécessite des droits admin)
Error: ports are not available: exposing port TCP 0.0.0.0:3306
```

Le service MySQL80 local occupe le port 3306 et ne peut pas être arrêté sans droits admin.

---

## 🚀 Solution 1 : PowerShell Administrateur (RECOMMANDÉ)

### Étape 1 : Ouvrir PowerShell en Administrateur

**Méthode 1 - Menu Démarrer :**
1. Cliquez sur le menu Démarrer
2. Tapez `PowerShell`
3. **Clic droit** sur "Windows PowerShell"
4. Sélectionnez **"Exécuter en tant qu'administrateur"**

**Méthode 2 - Raccourci clavier :**
1. `Win + X`
2. Sélectionnez **"Terminal (Admin)"** ou **"PowerShell (Admin)"**

### Étape 2 : Arrêter MySQL Local

```powershell
# Naviguer vers le projet
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"

# Arrêter le service MySQL
Stop-Service -Name MySQL80 -Force

# Vérifier qu'il est arrêté
Get-Service -Name MySQL80
```

**Résultat attendu :**
```
Status   Name               DisplayName
------   ----               -----------
Stopped  MySQL80            MySQL80
```

### Étape 3 : Démarrer l'Application

**Dans le même PowerShell Admin :**

```powershell
.\start-application.ps1
```

---

## 🔧 Solution 2 : Utiliser le Port 3307 (ALTERNATIF)

Si vous ne pouvez pas obtenir les droits admin, utilisez un port différent pour Docker MySQL.

### Créer une configuration alternative

```powershell
# Copier la configuration MySQL
copy backend-java\src\main\docker\mysql.yml backend-java\src\main\docker\mysql-3307.yml
```

### Modifier le port dans mysql-3307.yml

Changez la ligne :
```yaml
ports:
  - '3306:3306'
```

En :
```yaml
ports:
  - '3307:3306'
```

### Mettre à jour .env

```env
DB_PORT=3307
```

### Démarrer avec la nouvelle configuration

```powershell
cd backend-java
docker-compose -f src/main/docker/mysql-3307.yml up -d
```

---

## 🎯 Solution 3 : Gestionnaire de Services Windows

### Méthode graphique sans PowerShell

1. **Ouvrir le Gestionnaire des Services :**
   - `Win + R`
   - Tapez `services.msc`
   - Appuyez sur `Entrée`

2. **Trouver MySQL80 :**
   - Cherchez "MySQL80" dans la liste
   - Faites défiler si nécessaire

3. **Arrêter le service :**
   - **Clic droit** sur "MySQL80"
   - Sélectionnez **"Arrêter"**
   - Confirmez si demandé

4. **Retourner à PowerShell et relancer :**
   ```powershell
   .\start-application.ps1
   ```

---

## 📋 Script d'Arrêt MySQL Admin

J'ai créé un script qui s'exécute automatiquement en admin.

### Utilisation

```powershell
.\stop-mysql-admin.ps1
```

Ce script :
1. Vérifie s'il tourne en mode admin
2. Se relance automatiquement en admin si nécessaire
3. Arrête le service MySQL80
4. Affiche le statut final

---

## ✅ Vérification

### Vérifier que MySQL local est arrêté

```powershell
Get-Service -Name MySQL80
```

**Résultat attendu :** Status = `Stopped`

### Vérifier que le port 3306 est libre

```powershell
Get-NetTCPConnection -LocalPort 3306 -ErrorAction SilentlyContinue
```

**Résultat attendu :** Aucun résultat (port libre)

---

## 🔄 Pour Redémarrer MySQL Local Plus Tard

```powershell
# En PowerShell Admin
Start-Service -Name MySQL80

# Ou via services.msc
# Clic droit sur MySQL80 → Démarrer
```

---

## 📊 Récapitulatif

| Solution | Avantages | Inconvénients |
|----------|-----------|---------------|
| **PowerShell Admin** | Simple, direct | Nécessite droits admin |
| **Port 3307** | Pas besoin d'admin, MySQL local reste actif | Configuration supplémentaire |
| **services.msc** | Interface graphique | Nécessite droits admin |
| **Script auto-admin** | Automatique | Windows peut demander confirmation |

---

## 🚀 Commande Rapide

**Si vous avez les droits admin :**

```powershell
# Ouvrir PowerShell en ADMIN puis :
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"
Stop-Service -Name MySQL80 -Force
.\start-application.ps1
```

**C'est la méthode la plus rapide !** ⚡

---

## 💡 Conseil

Pour le développement, il est recommandé d'arrêter MySQL local et d'utiliser Docker MySQL. Cela évite les conflits et assure que l'environnement de développement est identique pour tous.

Si vous devez garder MySQL local actif, utilisez la Solution 2 avec le port 3307.
