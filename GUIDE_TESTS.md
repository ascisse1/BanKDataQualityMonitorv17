# Guide de Tests - Moniteur Qualité des Données BSIC

## 📖 Introduction

Ce guide vous permet de tester toutes les fonctionnalités de l'application avec des cas pratiques réels.

## 🎯 Architecture de l'application

```
┌─────────────────────────────────────────────────────┐
│           Frontend React (Port 5174)                │
│  - Interface utilisateur                            │
│  - Tableaux de bord                                 │
│  - Visualisations                                   │
└────────────────┬────────────────────────────────────┘
                 │
                 │ HTTP/REST API
                 ▼
┌─────────────────────────────────────────────────────┐
│        Backend Java Spring Boot (Port 8080)         │
│  - API REST                                         │
│  - Logique métier                                   │
│  - Authentification JWT                             │
│  - Validation des données                           │
└────────┬────────────────────────────────────────────┘
         │
         ├─────────────────┬─────────────────┐
         ▼                 ▼                 ▼
┌─────────────┐  ┌─────────────┐  ┌──────────────┐
│   MySQL     │  │  Informix   │  │   Supabase   │
│  (Metadata) │  │  (Source)   │  │  (Optional)  │
└─────────────┘  └─────────────┘  └──────────────┘
```

## 👥 Rôles et Permissions

### 1. Administrateur (ADMIN)
- **Login :** `admin` / `admin123`
- **Accès complet** à toutes les fonctionnalités
- Peut gérer les utilisateurs
- Peut voir toutes les agences
- Peut modifier la configuration

### 2. Auditeur (AUDITOR)
- **Login :** `auditor` / `auditor123`
- Consultation de toutes les données
- Validation des corrections
- Génération de rapports
- **Ne peut pas** modifier la configuration

### 3. Utilisateur Agence (AGENCY_USER)
- **Login :** `AG001` / `agency123` (Agence 001)
- **Login :** `AG002` / `agency123` (Agence 002)
- Voit **uniquement** les anomalies de son agence
- Peut corriger les anomalies de son agence
- Peut consulter les statistiques de son agence

---

## 🧪 Tests par Module

## Module 1 : Authentification

### Test 1.1 : Connexion avec compte Administrateur

**Objectif :** Tester la connexion avec un compte administrateur

**Étapes :**
1. Accédez à http://localhost:5174/login
2. Sélectionnez "Authentification Locale"
3. Entrez :
   - Nom d'utilisateur : `admin`
   - Mot de passe : `admin123`
4. Cliquez sur "Se connecter"

**Résultat attendu :**
- ✅ Redirection vers `/dashboard`
- ✅ Notification "Connexion réussie"
- ✅ Nom d'utilisateur affiché dans le header
- ✅ Menu latéral complet visible

### Test 1.2 : Connexion avec compte Agence

**Objectif :** Vérifier les restrictions d'accès par agence

**Étapes :**
1. Déconnectez-vous (cliquez sur l'icône utilisateur > Déconnexion)
2. Connectez-vous avec :
   - Nom d'utilisateur : `AG001`
   - Mot de passe : `agency123`

**Résultat attendu :**
- ✅ Connexion réussie
- ✅ Menu limité (pas d'accès à la gestion des utilisateurs)
- ✅ Badge "Agence: AG001" visible
- ✅ Seules les données de l'agence 001 sont visibles

### Test 1.3 : Échec de connexion

**Objectif :** Tester la gestion des erreurs d'authentification

**Étapes :**
1. Tentez de vous connecter avec :
   - Nom d'utilisateur : `admin`
   - Mot de passe : `wrongpassword`

**Résultat attendu :**
- ❌ Connexion refusée
- ❌ Message d'erreur : "Nom d'utilisateur ou mot de passe invalide"
- ❌ Reste sur la page de connexion

### Test 1.4 : Changement de mot de passe

**Objectif :** Tester la modification du mot de passe

**Étapes :**
1. Connectez-vous avec `admin` / `admin123`
2. Cliquez sur l'icône utilisateur > "Changer le mot de passe"
3. Entrez :
   - Mot de passe actuel : `admin123`
   - Nouveau mot de passe : `newpassword123`
   - Confirmer : `newpassword123`
4. Cliquez sur "Changer le mot de passe"

**Résultat attendu :**
- ✅ Message de succès
- ✅ Déconnexion automatique
- ✅ Nouvelle connexion avec le nouveau mot de passe fonctionne

**⚠️ Important :** Remettez le mot de passe par défaut après ce test !

---

## Module 2 : Dashboard Principal

**Prérequis :** Connectez-vous en tant qu'administrateur

### Test 2.1 : Vue d'ensemble du dashboard

**Objectif :** Vérifier l'affichage des statistiques principales

**Étapes :**
1. Accédez à `/dashboard`
2. Observez les cartes de statistiques en haut

**Résultat attendu :**
- ✅ Carte "Total Clients" avec un nombre
- ✅ Carte "Anomalies Détectées" avec un nombre et un pourcentage
- ✅ Carte "Clients FATCA" avec un nombre
- ✅ Carte "Taux de Qualité" avec un pourcentage
- ✅ Toutes les valeurs proviennent d'Informix (pas de données fictives)

### Test 2.2 : Graphique des tendances d'anomalies

**Objectif :** Visualiser l'évolution des anomalies

**Étapes :**
1. Dans le dashboard, localisez le graphique "Tendance des anomalies"
2. Survolez les points du graphique avec la souris

**Résultat attendu :**
- ✅ Graphique en courbe avec plusieurs lignes
- ✅ Légende indiquant : Individuelles, Entreprises, Institutionnelles
- ✅ Tooltip affiche les valeurs au survol
- ✅ Données des 7 derniers jours

### Test 2.3 : Répartition par type de client

**Objectif :** Visualiser la distribution des clients

**Étapes :**
1. Localisez le graphique en donut "Répartition par type de client"
2. Cliquez sur un segment

**Résultat attendu :**
- ✅ Segments : Individuels, Entreprises, Institutionnels
- ✅ Pourcentages affichés
- ✅ Légende avec le nombre de clients par type

### Test 2.4 : Anomalies récentes

**Objectif :** Consulter les dernières anomalies détectées

**Étapes :**
1. Faites défiler vers le bas
2. Trouvez le tableau "Anomalies Récentes"

**Résultat attendu :**
- ✅ Liste des 10 dernières anomalies
- ✅ Colonnes : Client, Champ, Valeur, Statut, Date
- ✅ Badge de couleur selon le statut
- ✅ Données réelles depuis Informix

### Test 2.5 : Top des champs en anomalie

**Objectif :** Identifier les champs problématiques

**Étapes :**
1. Localisez le graphique "Top des champs en anomalie"

**Résultat attendu :**
- ✅ Graphique en barres horizontales
- ✅ Liste des champs avec le plus d'anomalies
- ✅ Nombre d'occurrences par champ

---

## Module 3 : Gestion des Anomalies

**Prérequis :** Connectez-vous en tant qu'administrateur

### Test 3.1 : Consultation des anomalies individuelles

**Objectif :** Visualiser les anomalies des clients particuliers

**Étapes :**
1. Cliquez sur "Anomalies" dans le menu latéral
2. Sélectionnez l'onglet "Individuels"

**Résultat attendu :**
- ✅ Tableau paginé avec les anomalies
- ✅ Colonnes : CLI, Nom, Champ en anomalie, Valeur actuelle, Statut, Agence
- ✅ Filtres disponibles : Agence, Statut, Recherche
- ✅ Boutons d'action : Corriger, Exporter

### Test 3.2 : Filtrage par agence

**Objectif :** Filtrer les anomalies d'une agence spécifique

**Étapes :**
1. Dans le tableau des anomalies individuelles
2. Cliquez sur le filtre "Agence"
3. Sélectionnez "AG001"

**Résultat attendu :**
- ✅ Seules les anomalies de l'agence AG001 sont affichées
- ✅ Le compteur est mis à jour
- ✅ Le filtre reste actif lors de la pagination

### Test 3.3 : Recherche d'un client spécifique

**Objectif :** Trouver les anomalies d'un client par son numéro

**Étapes :**
1. Dans la barre de recherche, tapez un numéro CLI (exemple : "10001")
2. Appuyez sur Entrée

**Résultat attendu :**
- ✅ Seules les anomalies du client recherché sont affichées
- ✅ Si aucun résultat : message "Aucune anomalie trouvée"
- ✅ Possibilité de réinitialiser la recherche

### Test 3.4 : Correction d'une anomalie

**Objectif :** Corriger une anomalie détectée

**Étapes :**
1. Repérez une anomalie avec statut "EN_ATTENTE"
2. Cliquez sur le bouton "Corriger" (icône crayon)
3. Une modal s'ouvre
4. Entrez la nouvelle valeur correcte
5. Ajoutez un commentaire (exemple : "Correction manuelle suite à vérification")
6. Cliquez sur "Sauvegarder"

**Résultat attendu :**
- ✅ Modal de correction s'ouvre
- ✅ Champ actuel pré-rempli
- ✅ Après sauvegarde : notification de succès
- ✅ Statut change à "CORRIGEE"
- ✅ Historique de correction enregistré

### Test 3.5 : Export des anomalies en Excel

**Objectif :** Exporter les données pour analyse externe

**Étapes :**
1. Dans le tableau des anomalies
2. Cliquez sur le bouton "Exporter Excel"
3. Attendez le téléchargement

**Résultat attendu :**
- ✅ Fichier Excel téléchargé (format .xlsx)
- ✅ Nom du fichier : `anomalies_individuelles_YYYYMMDD.xlsx`
- ✅ Contient toutes les colonnes du tableau
- ✅ Respecte les filtres actifs

### Test 3.6 : Export en PDF

**Objectif :** Générer un rapport PDF

**Étapes :**
1. Cliquez sur "Exporter PDF"

**Résultat attendu :**
- ✅ Fichier PDF téléchargé
- ✅ Contient le logo BSIC
- ✅ Tableau formaté avec les données
- ✅ Date de génération incluse

### Test 3.7 : Anomalies des entreprises

**Objectif :** Consulter les anomalies des clients corporates

**Étapes :**
1. Cliquez sur l'onglet "Entreprises"

**Résultat attendu :**
- ✅ Tableau avec les anomalies des entreprises
- ✅ Colonnes spécifiques : CLI Entreprise, Raison sociale, etc.
- ✅ Mêmes fonctionnalités de filtrage et export

### Test 3.8 : Anomalies par agence

**Objectif :** Vue agrégée des anomalies par agence

**Étapes :**
1. Cliquez sur l'onglet "Par Agence"

**Résultat attendu :**
- ✅ Tableau récapitulatif : Code agence, Nom, Nombre d'anomalies
- ✅ Tri possible par nombre d'anomalies
- ✅ Clic sur une ligne affiche les détails de l'agence

### Test 3.9 : Accès restreint utilisateur agence

**Objectif :** Vérifier les restrictions d'accès

**Étapes :**
1. Déconnectez-vous
2. Connectez-vous avec `AG001` / `agency123`
3. Allez sur "Anomalies"

**Résultat attendu :**
- ✅ Seules les anomalies de l'agence AG001 sont visibles
- ✅ Filtres d'agence désactivés (car limité à une agence)
- ✅ Peut corriger les anomalies de son agence
- ✅ Badge "Agence: AG001" visible en permanence

---

## Module 4 : FATCA (Foreign Account Tax Compliance Act)

**Prérequis :** Connectez-vous en tant qu'administrateur

### Test 4.1 : Vue d'ensemble FATCA

**Objectif :** Consulter les statistiques FATCA

**Étapes :**
1. Cliquez sur "FATCA" dans le menu
2. Observez les cartes de statistiques

**Résultat attendu :**
- ✅ Total clients FATCA
- ✅ À vérifier
- ✅ Confirmés
- ✅ Exclus
- ✅ En attente
- ✅ Graphique de tendance mensuelle

### Test 4.2 : Liste des clients FATCA individuels

**Objectif :** Consulter les clients particuliers FATCA

**Étapes :**
1. Sélectionnez l'onglet "Clients Individuels"

**Résultat attendu :**
- ✅ Tableau avec : CLI, Nom, Nationalité, Pays de naissance, Statut FATCA
- ✅ Indicateurs FATCA colorés (badges)
- ✅ Filtres par statut : À vérifier, Confirmé, Exclu, En attente

### Test 4.3 : Filtrage par statut FATCA

**Objectif :** Filtrer par statut de conformité

**Étapes :**
1. Cliquez sur le filtre "Statut"
2. Sélectionnez "A_VERIFIER"

**Résultat attendu :**
- ✅ Seuls les clients à vérifier sont affichés
- ✅ Badge orange "À vérifier" visible
- ✅ Compteur mis à jour

### Test 4.4 : Indicateurs FATCA

**Objectif :** Comprendre les indicateurs de risque

**Étapes :**
1. Observez les colonnes des indicateurs
2. Repérez les icônes/badges de couleur

**Résultat attendu :**
- ✅ Indicateur Nationalité (si pays à risque)
- ✅ Indicateur Lieu de naissance
- ✅ Indicateur Adresse
- ✅ Indicateur Téléphone
- ✅ Indicateur Procuration
- ✅ Couleurs : Rouge (critique), Orange (attention), Vert (OK)

### Test 4.5 : Détails d'un client FATCA

**Objectif :** Consulter les détails complets

**Étapes :**
1. Cliquez sur une ligne du tableau
2. Une modal s'ouvre avec les détails

**Résultat attendu :**
- ✅ Informations complètes du client
- ✅ Tous les indicateurs FATCA détaillés
- ✅ Historique des modifications de statut
- ✅ Notes éventuelles

### Test 4.6 : Mise à jour du statut FATCA

**Objectif :** Modifier le statut de conformité d'un client

**Étapes :**
1. Sélectionnez un client avec statut "A_VERIFIER"
2. Cliquez sur "Modifier le statut"
3. Sélectionnez le nouveau statut : "CONFIRME"
4. Ajoutez une note : "Vérification documentaire effectuée"
5. Cliquez sur "Enregistrer"

**Résultat attendu :**
- ✅ Statut mis à jour
- ✅ Badge change de couleur (vert pour confirmé)
- ✅ Date de modification enregistrée
- ✅ Nom de l'utilisateur enregistré
- ✅ Note visible dans l'historique

### Test 4.7 : Clients corporates FATCA

**Objectif :** Consulter les entreprises FATCA

**Étapes :**
1. Cliquez sur l'onglet "Clients Corporates"

**Résultat attendu :**
- ✅ Tableau des entreprises
- ✅ Colonnes : CLI, Raison sociale, Pays d'immatriculation, Résidence fiscale
- ✅ Indicateurs spécifiques aux entreprises
- ✅ Mêmes fonctionnalités de filtrage et mise à jour

### Test 4.8 : Export FATCA pour autorités

**Objectif :** Générer un rapport pour les autorités fiscales

**Étapes :**
1. Filtrez les clients "CONFIRME"
2. Cliquez sur "Exporter pour déclaration"
3. Sélectionnez le format : IRS (XML)

**Résultat attendu :**
- ✅ Fichier XML téléchargé
- ✅ Format conforme IRS/OCDE
- ✅ Contient toutes les informations requises
- ✅ Validation du schéma XML

### Test 4.9 : Analyse des pays à risque

**Objectif :** Identifier les concentrations géographiques

**Étapes :**
1. Cliquez sur l'onglet "Analyse"
2. Consultez le graphique "Répartition par pays"

**Résultat attendu :**
- ✅ Carte du monde ou graphique par pays
- ✅ Nombre de clients par pays
- ✅ Pays à haut risque FATCA mis en évidence
- ✅ Possibilité de cliquer pour voir les clients d'un pays

---

## Module 5 : Rapports et Analyses

**Prérequis :** Connectez-vous en tant qu'auditeur ou administrateur

### Test 5.1 : Rapport de validation de données

**Objectif :** Générer un rapport de qualité des données

**Étapes :**
1. Cliquez sur "Rapports" dans le menu
2. Sélectionnez "Rapport de validation"
3. Choisissez la période : Du 01/01/2024 au 31/12/2024
4. Sélectionnez le type : "Tous les clients"
5. Cliquez sur "Générer"

**Résultat attendu :**
- ✅ Rapport PDF généré
- ✅ Contient :
  - Synthèse exécutive
  - Statistiques globales
  - Taux de qualité par catégorie
  - Liste des anomalies principales
  - Graphiques de tendance
  - Recommandations

### Test 5.2 : Rapport FATCA mensuel

**Objectif :** Rapport mensuel pour la conformité

**Étapes :**
1. Dans "Rapports", sélectionnez "Rapport FATCA"
2. Choisissez le mois : Décembre 2024
3. Cliquez sur "Générer"

**Résultat attendu :**
- ✅ Rapport détaillé mensuel
- ✅ Nombre de nouveaux clients FATCA
- ✅ Statuts mis à jour dans le mois
- ✅ Évolution par rapport au mois précédent
- ✅ Liste des actions requises

### Test 5.3 : Rapport par agence

**Objectif :** Performance d'une agence spécifique

**Étapes :**
1. Sélectionnez "Rapport d'agence"
2. Choisissez l'agence : AG001
3. Période : Trimestre Q4 2024
4. Générez le rapport

**Résultat attendu :**
- ✅ Statistiques de l'agence
- ✅ Nombre d'anomalies détectées
- ✅ Taux de correction
- ✅ Temps moyen de résolution
- ✅ Comparaison avec les autres agences
- ✅ Top 5 des types d'anomalies

### Test 5.4 : Export des KPI

**Objectif :** Exporter les indicateurs de performance

**Étapes :**
1. Cliquez sur "KPI Dashboard"
2. Cliquez sur "Exporter KPI"
3. Sélectionnez le format : Excel

**Résultat attendu :**
- ✅ Fichier Excel avec plusieurs onglets
- ✅ Onglets : Qualité globale, Anomalies, FATCA, Performance
- ✅ Graphiques inclus
- ✅ Données actualisées

### Test 5.5 : Rapport de correction

**Objectif :** Suivi des corrections effectuées

**Étapes :**
1. Sélectionnez "Rapport de correction"
2. Période : 7 derniers jours
3. Filtrez par utilisateur : admin
4. Générez

**Résultat attendu :**
- ✅ Liste des corrections effectuées
- ✅ Date, heure, utilisateur
- ✅ Ancienne valeur → Nouvelle valeur
- ✅ Commentaires associés
- ✅ Statut de validation

---

## Module 6 : Configuration et Administration

**Prérequis :** Connectez-vous en tant qu'administrateur UNIQUEMENT

### Test 6.1 : Gestion des utilisateurs

**Objectif :** Créer un nouvel utilisateur

**Étapes :**
1. Cliquez sur "Utilisateurs" dans le menu
2. Cliquez sur "Ajouter un utilisateur"
3. Remplissez :
   - Nom d'utilisateur : `testuser`
   - Email : `testuser@bsic.bank`
   - Prénom : Test
   - Nom : User
   - Rôle : AGENCY_USER
   - Agence : AG003
   - Mot de passe : `test123`
4. Cliquez sur "Créer"

**Résultat attendu :**
- ✅ Utilisateur créé avec succès
- ✅ Apparaît dans la liste des utilisateurs
- ✅ Email de notification envoyé (si configuré)
- ✅ Peut se connecter avec les credentials

### Test 6.2 : Modification d'un utilisateur

**Objectif :** Mettre à jour les informations d'un utilisateur

**Étapes :**
1. Dans la liste des utilisateurs
2. Cliquez sur l'icône "Modifier" pour `testuser`
3. Changez le rôle en : AUDITOR
4. Cliquez sur "Enregistrer"

**Résultat attendu :**
- ✅ Modifications enregistrées
- ✅ Nouveau rôle effectif immédiatement
- ✅ L'utilisateur voit les nouvelles permissions au prochain login

### Test 6.3 : Désactivation d'un utilisateur

**Objectif :** Bloquer l'accès d'un utilisateur

**Étapes :**
1. Dans la liste des utilisateurs
2. Cliquez sur le toggle "Actif/Inactif" pour `testuser`
3. Confirmez la désactivation

**Résultat attendu :**
- ✅ Statut change à "Inactif"
- ✅ Badge rouge affiché
- ✅ L'utilisateur ne peut plus se connecter
- ✅ Sessions actives terminées

### Test 6.4 : Configuration des règles de validation

**Objectif :** Définir les règles de qualité des données

**Étapes :**
1. Cliquez sur "Configuration" > "Règles de validation"
2. Cliquez sur "Ajouter une règle"
3. Configurez :
   - Champ : TELEPHONE
   - Type : Format
   - Règle : Regex `^[0-9]{8,10}$`
   - Sévérité : Critique
   - Message : "Le numéro de téléphone doit contenir 8 à 10 chiffres"
4. Cliquez sur "Enregistrer"

**Résultat attendu :**
- ✅ Règle créée
- ✅ Apparaît dans la liste des règles actives
- ✅ S'applique lors de la prochaine validation
- ✅ Peut être testée avec un exemple

### Test 6.5 : Test d'une règle de validation

**Objectif :** Vérifier qu'une règle fonctionne

**Étapes :**
1. Dans "Règles de validation"
2. Sélectionnez la règle TELEPHONE
3. Cliquez sur "Tester"
4. Entrez une valeur de test : `123` (invalide)
5. Puis : `76543210` (valide)

**Résultat attendu :**
- ✅ Test 1 : ❌ Erreur détectée avec le message configuré
- ✅ Test 2 : ✅ Validation réussie
- ✅ Explication de la règle affichée

### Test 6.6 : Configuration de la connexion Core Banking

**Objectif :** Configurer la connexion Informix

**Étapes :**
1. Cliquez sur "Configuration" > "Core Banking"
2. Vérifiez/Modifiez :
   - Type : Informix
   - Serveur : 10.3.0.66
   - Port : 1526
   - Base : bdmsa
   - Serveur Informix : ol_bdmsa
3. Cliquez sur "Tester la connexion"

**Résultat attendu :**
- ✅ Message : "Connexion réussie"
- ✅ Informations sur la base affichées (version, nombre de tables)
- ✅ Si échec : message d'erreur détaillé

### Test 6.7 : Planification des jobs RPA

**Objectif :** Configurer l'extraction automatique

**Étapes :**
1. Cliquez sur "Configuration" > "Jobs RPA"
2. Cliquez sur "Nouveau job"
3. Configurez :
   - Nom : "Extraction clients quotidienne"
   - Type : Extraction complète
   - Planification : Tous les jours à 02:00
   - Tables : clients, comptes, anomalies
4. Cliquez sur "Créer"

**Résultat attendu :**
- ✅ Job créé
- ✅ Statut : "Planifié"
- ✅ Prochaine exécution affichée
- ✅ Peut être exécuté manuellement

### Test 6.8 : Exécution manuelle d'un job

**Objectif :** Lancer un job immédiatement

**Étapes :**
1. Dans la liste des jobs
2. Sélectionnez "Extraction clients quotidienne"
3. Cliquez sur "Exécuter maintenant"
4. Observez le statut

**Résultat attendu :**
- ✅ Statut change à "En cours"
- ✅ Barre de progression affichée
- ✅ Logs en temps réel visibles
- ✅ À la fin : Statut "Terminé" avec succès ou erreur
- ✅ Statistiques : Nombre de lignes traitées

### Test 6.9 : Gestion des agences

**Objectif :** Ajouter une nouvelle agence

**Étapes :**
1. Cliquez sur "Configuration" > "Agences"
2. Cliquez sur "Ajouter une agence"
3. Remplissez :
   - Code : AG010
   - Nom : Agence Test Bamako
   - Adresse : Rue de Test, Bamako
   - Téléphone : 76543210
   - Email : ag010@bsic.bank
   - Responsable : Amadou Diallo
4. Cliquez sur "Enregistrer"

**Résultat attendu :**
- ✅ Agence créée
- ✅ Apparaît dans la liste
- ✅ Disponible dans les filtres
- ✅ Peut être assignée aux utilisateurs

---

## Module 7 : Workflow et Tickets

**Prérequis :** Connectez-vous en tant qu'administrateur

### Test 7.1 : Création d'un ticket

**Objectif :** Créer un ticket pour une anomalie complexe

**Étapes :**
1. Cliquez sur "Tickets" dans le menu
2. Cliquez sur "Nouveau ticket"
3. Remplissez :
   - Titre : "Anomalie récurrente sur les adresses"
   - Description : "Plusieurs clients ont des adresses incomplètes"
   - Priorité : Haute
   - Type : Anomalie
   - Agence : AG001
   - Client concerné : CLI10001
4. Cliquez sur "Créer"

**Résultat attendu :**
- ✅ Ticket créé avec un numéro unique (ex: TICK-2024-001)
- ✅ Statut : "Nouveau"
- ✅ Notification envoyée à l'équipe
- ✅ Visible dans la liste des tickets

### Test 7.2 : Affectation d'un ticket

**Objectif :** Assigner un ticket à un utilisateur

**Étapes :**
1. Ouvrez le ticket TICK-2024-001
2. Cliquez sur "Assigner"
3. Sélectionnez l'utilisateur : auditor
4. Ajoutez un commentaire : "Merci de vérifier"
5. Cliquez sur "Assigner"

**Résultat attendu :**
- ✅ Ticket assigné à l'auditeur
- ✅ Statut change à "Assigné"
- ✅ Email envoyé à l'auditeur (si configuré)
- ✅ Apparaît dans le tableau de bord de l'auditeur

### Test 7.3 : Ajout de commentaires

**Objectif :** Collaborer via les commentaires

**Étapes :**
1. Ouvrez le ticket
2. Faites défiler vers "Commentaires"
3. Ajoutez : "J'ai vérifié les données source"
4. Cliquez sur "Ajouter"

**Résultat attendu :**
- ✅ Commentaire ajouté
- ✅ Horodaté
- ✅ Nom de l'utilisateur affiché
- ✅ Historique chronologique

### Test 7.4 : Ajout de pièces jointes

**Objectif :** Joindre des documents au ticket

**Étapes :**
1. Dans le ticket, section "Documents"
2. Cliquez sur "Ajouter un document"
3. Sélectionnez un fichier (PDF, Excel, image)
4. Ajoutez une description : "Capture d'écran de l'anomalie"
5. Uploadez

**Résultat attendu :**
- ✅ Document uploadé
- ✅ Icône selon le type de fichier
- ✅ Taille du fichier affichée
- ✅ Peut être téléchargé ou prévisualisé

### Test 7.5 : Changement de statut du ticket

**Objectif :** Faire progresser le ticket dans le workflow

**Étapes :**
1. Ouvrez le ticket
2. Cliquez sur "Changer le statut"
3. Sélectionnez : "En cours"
4. Ajoutez une note : "Correction en cours"
5. Enregistrez

**Résultat attendu :**
- ✅ Statut mis à jour
- ✅ Badge de couleur change
- ✅ Historique enregistré
- ✅ Notification aux parties concernées

### Test 7.6 : Résolution d'un ticket

**Objectif :** Clôturer un ticket

**Étapes :**
1. Ouvrez le ticket
2. Cliquez sur "Résoudre"
3. Sélectionnez la résolution : "Corrigé"
4. Ajoutez un résumé : "Toutes les adresses ont été mises à jour"
5. Cliquez sur "Résoudre"

**Résultat attendu :**
- ✅ Statut : "Résolu"
- ✅ Date de résolution enregistrée
- ✅ Durée de résolution calculée
- ✅ Notification envoyée
- ✅ Ticket archivé (mais consultable)

### Test 7.7 : Réouverture d'un ticket

**Objectif :** Rouvrir un ticket si le problème persiste

**Étapes :**
1. Dans la liste des tickets, filtrez "Résolus"
2. Sélectionnez le ticket résolu
3. Cliquez sur "Rouvrir"
4. Justifiez : "Le problème est réapparu"

**Résultat attendu :**
- ✅ Statut : "Réouvert"
- ✅ Historique de réouverture
- ✅ Notification aux parties concernées
- ✅ Compteurs KPI mis à jour

### Test 7.8 : Tableau de bord des tickets

**Objectif :** Vue d'ensemble des tickets

**Étapes :**
1. Sur la page Tickets, observez les statistiques

**Résultat attendu :**
- ✅ Nombre total de tickets
- ✅ Nouveaux tickets
- ✅ En cours
- ✅ Résolus ce mois
- ✅ Temps moyen de résolution
- ✅ Graphiques de répartition

---

## Module 8 : Suivi Global (Tracking)

**Prérequis :** Connectez-vous en tant qu'administrateur ou auditeur

### Test 8.1 : Historique des chargements de données

**Objectif :** Suivre les extractions depuis Informix

**Étapes :**
1. Cliquez sur "Suivi" dans le menu
2. Sélectionnez l'onglet "Chargements"

**Résultat attendu :**
- ✅ Liste des chargements : Date, Source, Nombre de lignes, Statut
- ✅ Statuts : Succès, Échec, En cours
- ✅ Durée d'exécution
- ✅ Logs détaillés accessibles

### Test 8.2 : Historique des corrections

**Objectif :** Audit trail des modifications

**Étapes :**
1. Cliquez sur l'onglet "Corrections"
2. Filtrez par période : 7 derniers jours

**Résultat attendu :**
- ✅ Toutes les corrections listées
- ✅ Qui a modifié quoi et quand
- ✅ Ancienne valeur → Nouvelle valeur
- ✅ Traçabilité complète

### Test 8.3 : Historique FATCA

**Objectif :** Suivre les changements de statut FATCA

**Étapes :**
1. Cliquez sur l'onglet "FATCA"
2. Recherchez un client spécifique

**Résultat attendu :**
- ✅ Historique complet des changements de statut
- ✅ Date, heure, utilisateur
- ✅ Ancien statut → Nouveau statut
- ✅ Notes associées

### Test 8.4 : Logs système

**Objectif :** Consulter les logs techniques

**Étapes :**
1. Cliquez sur l'onglet "Logs"
2. Filtrez par niveau : Erreur

**Résultat attendu :**
- ✅ Liste des erreurs système
- ✅ Timestamp précis
- ✅ Message d'erreur
- ✅ Stack trace si disponible
- ✅ Possibilité d'exporter

---

## Module 9 : KPI et Métriques

**Prérequis :** Connectez-vous en tant qu'administrateur ou auditeur

### Test 9.1 : KPI Dashboard

**Objectif :** Vue d'ensemble des indicateurs

**Étapes :**
1. Cliquez sur "KPI" dans le menu
2. Observez les indicateurs

**Résultat attendu :**
- ✅ Taux de qualité global (pourcentage)
- ✅ Nombre d'anomalies actives
- ✅ Taux de correction (pourcentage)
- ✅ Temps moyen de correction (heures/jours)
- ✅ Évolution sur 30 jours

### Test 9.2 : KPI par agence

**Objectif :** Comparer les performances

**Étapes :**
1. Cliquez sur "Par agence"
2. Consultez le tableau comparatif

**Résultat attendu :**
- ✅ Classement des agences
- ✅ Score de qualité par agence
- ✅ Nombre d'anomalies
- ✅ Taux de correction
- ✅ Graphique comparatif

### Test 9.3 : Tendances mensuelles

**Objectif :** Analyser l'évolution

**Étapes :**
1. Sélectionnez "Tendances"
2. Période : 12 derniers mois

**Résultat attendu :**
- ✅ Graphique en courbe
- ✅ Évolution de la qualité
- ✅ Pic d'anomalies identifiés
- ✅ Tendance générale (amélioration/dégradation)

### Test 9.4 : Export des métriques

**Objectif :** Exporter pour analyse externe

**Étapes :**
1. Cliquez sur "Exporter KPI"
2. Sélectionnez Excel

**Résultat attendu :**
- ✅ Fichier Excel avec plusieurs onglets
- ✅ Données brutes
- ✅ Graphiques
- ✅ Calculs automatiques

---

## 📊 Scénarios de Test Complets

### Scénario 1 : Cycle complet de correction d'anomalie

**Durée estimée :** 10 minutes

1. **Admin** : Détecte une anomalie dans le dashboard
2. **Admin** : Crée un ticket pour l'anomalie
3. **Admin** : Assigne le ticket à un utilisateur d'agence
4. **Utilisateur AG001** : Reçoit la notification
5. **Utilisateur AG001** : Consulte l'anomalie
6. **Utilisateur AG001** : Corrige l'anomalie
7. **Auditeur** : Valide la correction
8. **Auditeur** : Clôture le ticket
9. **Admin** : Vérifie que le KPI est mis à jour

### Scénario 2 : Workflow FATCA complet

**Durée estimée :** 15 minutes

1. **Système** : Extraction quotidienne des nouveaux clients
2. **Système** : Détection automatique des indicateurs FATCA
3. **Auditeur** : Consulte les nouveaux clients FATCA
4. **Auditeur** : Analyse les indicateurs de risque
5. **Auditeur** : Met à jour les statuts après vérification
6. **Admin** : Génère le rapport mensuel FATCA
7. **Admin** : Exporte pour déclaration aux autorités

### Scénario 3 : Audit de données mensuel

**Durée estimée :** 20 minutes

1. **Admin** : Lance l'extraction complète depuis Informix
2. **Système** : Applique toutes les règles de validation
3. **Système** : Génère les anomalies
4. **Auditeur** : Consulte le rapport de qualité
5. **Auditeur** : Identifie les agences problématiques
6. **Auditeur** : Crée des tickets pour chaque agence
7. **Admin** : Planifie une réunion de suivi

---

## 🔍 Tests de Performance

### Test P1 : Chargement de grandes quantités de données

**Objectif :** Tester avec 100 000 clients

**Étapes :**
1. Utilisez l'import CSV avec un fichier volumineux
2. Observez le temps de traitement

**Seuils acceptables :**
- ✅ 10 000 lignes : < 30 secondes
- ✅ 50 000 lignes : < 2 minutes
- ✅ 100 000 lignes : < 5 minutes

### Test P2 : Pagination et filtrage

**Objectif :** Réactivité de l'interface

**Étapes :**
1. Ouvrez un tableau avec beaucoup de données
2. Changez de page
3. Appliquez des filtres

**Résultat attendu :**
- ✅ Changement de page : < 1 seconde
- ✅ Application de filtre : < 2 secondes
- ✅ Recherche : < 1 seconde

### Test P3 : Exports volumineux

**Objectif :** Export de 50 000 lignes

**Étapes :**
1. Sélectionnez toutes les anomalies
2. Exportez en Excel

**Résultat attendu :**
- ✅ Génération : < 10 secondes
- ✅ Fichier téléchargé correctement
- ✅ Toutes les données présentes

---

## 🔒 Tests de Sécurité

### Test S1 : Tentative d'accès non autorisé

**Objectif :** Vérifier les contrôles d'accès

**Étapes :**
1. Connectez-vous avec `AG001`
2. Essayez d'accéder à : http://localhost:5174/users
3. Essayez d'accéder aux données de l'agence AG002

**Résultat attendu :**
- ❌ Accès refusé à /users
- ❌ Redirection vers dashboard
- ❌ Aucune donnée d'AG002 visible

### Test S2 : Expiration de session

**Objectif :** Vérifier l'expiration du token JWT

**Étapes :**
1. Connectez-vous
2. Attendez 24 heures (ou modifiez JWT_EXPIRES_IN pour test)
3. Essayez d'accéder à une page

**Résultat attendu :**
- ❌ Token expiré
- ❌ Redirection vers login
- ✅ Message : "Session expirée"

### Test S3 : Injection SQL

**Objectif :** Tester la protection contre les injections

**Étapes :**
1. Dans la barre de recherche, entrez : `' OR '1'='1`
2. Dans les filtres, essayez : `<script>alert('XSS')</script>`

**Résultat attendu :**
- ✅ Aucune injection SQL
- ✅ Script XSS échappé/bloqué
- ✅ Requêtes paramétrées utilisées

---

## ✅ Checklist de validation finale

Avant de mettre en production :

- [ ] Tous les utilisateurs par défaut peuvent se connecter
- [ ] Les données Informix sont correctement récupérées
- [ ] Les anomalies sont détectées et affichées
- [ ] Les corrections sont enregistrées
- [ ] Les exports fonctionnent (Excel, PDF)
- [ ] Les filtres fonctionnent correctement
- [ ] La pagination est fluide
- [ ] Les graphiques s'affichent correctement
- [ ] Le workflow des tickets fonctionne
- [ ] Les rapports se génèrent sans erreur
- [ ] Les permissions par rôle sont respectées
- [ ] La session expire après la durée configurée
- [ ] Les logs sont enregistrés
- [ ] Les performances sont acceptables
- [ ] Aucune erreur dans la console navigateur
- [ ] Aucune erreur dans les logs backend

---

## 📞 Support et Documentation

Pour plus d'informations :
- Guide de démarrage : `GUIDE_DEMARRAGE.md`
- Documentation API : http://localhost:8080/swagger-ui.html
- Logs backend : `backend-java/logs/application.log`
- Logs frontend : Console navigateur (F12)

**Note :** Ces tests couvrent les fonctionnalités principales. Des tests supplémentaires peuvent être nécessaires selon vos besoins spécifiques.
