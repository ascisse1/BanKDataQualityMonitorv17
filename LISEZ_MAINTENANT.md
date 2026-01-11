# 🔴 LISEZ MAINTENANT - Action Immédiate Requise

## Le Problème

Le service **MySQL80** local occupe le port 3306.  
Docker ne peut pas démarrer son MySQL.

---

## ⚡ LA SOLUTION LA PLUS RAPIDE

### 1️⃣ Fermer ce PowerShell

### 2️⃣ Ouvrir PowerShell EN ADMINISTRATEUR

**Comment ?**
- Menu Démarrer → Tapez `PowerShell`
- **Clic droit** → "Exécuter en tant qu'administrateur"

### 3️⃣ Copier-Coller ces 3 lignes

```powershell
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13"
Stop-Service -Name MySQL80 -Force
.\start-application.ps1
```

### ✅ C'EST TOUT !

L'application va démarrer automatiquement.

---

## 🔧 SOLUTION ALTERNATIVE (Sans Admin)

Si vous ne pouvez pas obtenir les droits administrateur :

```powershell
.\start-with-port-3307.ps1
```

Cette solution utilise le port **3307** au lieu de 3306.  
Votre MySQL local peut rester actif.

---

## 📝 Résumé

| Action | Commande |
|--------|----------|
| **Avec droits admin** (recommandé) | Ouvrir PowerShell ADMIN → `Stop-Service -Name MySQL80 -Force` → `.\start-application.ps1` |
| **Sans droits admin** | `.\start-with-port-3307.ps1` |
| **Script automatique** | `.\stop-mysql-admin.ps1` puis `.\start-application.ps1` |

---

## 🎯 Après le Démarrage

1. Attendez ~30 secondes
2. Ouvrez http://localhost:5174
3. Connexion : **admin@bsic.ci** / **admin123**

---

## 📚 Plus d'Informations

- `SOLUTION_IMMEDIATE.md` - Guide complet des 3 solutions
- `SOLUTION_ADMIN_REQUIRED.md` - Détails sur les droits admin
- `stop-mysql-admin.ps1` - Script qui s'auto-élève en admin
- `start-with-port-3307.ps1` - Démarrage sur port alternatif

---

## 🆘 Aide Rapide

**Vérifier MySQL local :**
```powershell
Get-Service -Name MySQL80
```

**Voir le statut actuel :**
```powershell
.\status.ps1
```

---

## ✨ Commande Magique (PowerShell ADMIN)

```powershell
cd "C:\Users\Laptop-ALSACI\Documents\Projet Dev\bank-data-quality-monitor-v13" ; Stop-Service -Name MySQL80 -Force ; .\start-application.ps1
```

Copiez-collez cette ligne dans PowerShell Administrateur et c'est réglé !

---

**Bonne chance !** 🚀
