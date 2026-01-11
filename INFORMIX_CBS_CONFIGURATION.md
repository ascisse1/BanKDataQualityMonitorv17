# Configuration Connexion Informix CBS

## Vue d'Ensemble

Ce guide explique comment configurer la connexion JDBC à votre base de données Informix CBS (Core Banking System) pour récupérer les données d'anomalies et FATCA en temps réel.

## Architecture

```
┌─────────────────────┐
│   Frontend React    │
│     (Port 5174)     │
└──────────┬──────────┘
           │ API calls
           ▼
┌─────────────────────┐
│   Spring Boot       │
│    (Port 8080)      │
│                     │
│  InformixDataController
│         │           │
└─────────┼───────────┘
          │ JDBC
          ▼
┌─────────────────────┐     ┌─────────────────────┐
│   MySQL Local       │     │  Informix CBS       │
│    (Port 3306)      │     │  (10.3.0.66:1526)   │
│                     │     │                     │
│  - Tickets          │     │  - bkcli (clients)  │
│  - Users            │     │  - Anomalies        │
│  - Corrections      │     │  - FATCA Data       │
└─────────────────────┘     └─────────────────────┘
```

## Prérequis

### 1. Driver JDBC Informix
Le driver est déjà inclus dans `pom.xml`:
```xml
<dependency>
    <groupId>com.ibm.informix</groupId>
    <artifactId>jdbc</artifactId>
    <version>4.50.10</version>
    <scope>runtime</scope>
</dependency>
```

### 2. Accès Réseau
- Le serveur Informix doit être accessible depuis votre machine
- Port 1526 (ou celui configuré) doit être ouvert
- Vérifiez avec: `telnet 10.3.0.66 1526`

### 3. Credentials
- Utilisateur avec droits de lecture sur la base `bdmsa`
- Accès aux tables: `bkcli`, `systables`

## Configuration

### Étape 1: Variables d'Environnement

Modifiez le fichier `.env` à la racine du projet:

```env
# Configuration Informix CBS
INFORMIX_HOST=10.3.0.66
INFORMIX_PORT=1526
INFORMIX_SERVER=ol_bdmsa
INFORMIX_DATABASE=bdmsa
INFORMIX_USER=bank
INFORMIX_PASSWORD=bank

# Activer l'intégration Informix
FEATURE_INFORMIX=true
```

### Étape 2: Vérifier application.yml

La configuration Spring Boot est dans `backend-java/src/main/resources/application.yml`:

```yaml
spring:
  datasource:
    informix:
      jdbc-url: jdbc:informix-sqli://${INFORMIX_HOST:10.3.0.66}:${INFORMIX_PORT:1526}/${INFORMIX_DATABASE:bdmsa}:INFORMIXSERVER=${INFORMIX_SERVER:ol_bdmsa};DELIMIDENT=Y;DB_LOCALE=en_US.utf8;CLIENT_LOCALE=en_US.utf8
      username: ${INFORMIX_USER:bank}
      password: ${INFORMIX_PASSWORD:bank}
      driver-class-name: com.informix.jdbc.IfxDriver
      hikari:
        maximum-pool-size: 10
        minimum-idle: 2
        connection-timeout: 30000
        idle-timeout: 300000
        max-lifetime: 1800000
        pool-name: InformixPool
        connection-test-query: SELECT FIRST 1 1 FROM systables

app:
  features:
    informix-integration: ${FEATURE_INFORMIX:true}
```

## API Endpoints Disponibles

Une fois configuré, ces endpoints sont disponibles:

### Test de Connexion
```
GET /api/informix/test-connection
```
Retourne le statut de connexion et le nombre de clients.

### Clients CBS
```
GET /api/informix/clients/{clientId}
GET /api/informix/clients/search?term=nom&limit=100
GET /api/informix/clients/statistics
```

### Anomalies CBS
```
GET /api/informix/anomalies?limit=1000&agencyCode=AG001&clientType=P
GET /api/informix/anomalies/detect?batchSize=5000
POST /api/informix/sync-anomalies?batchSize=5000
```

### FATCA CBS
```
GET /api/informix/fatca?limit=1000&status=P&clientType=P
GET /api/informix/fatca/statistics
GET /api/informix/fatca/us-persons?limit=500
POST /api/informix/sync-fatca?batchSize=5000
```

## Mapping des Tables CBS

### Table `bkcli` (Clients) - DELTA-BANK Version 10.0

#### Informations Client de Base
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| cli | client_id | CHAR(15) | Code client (cle primaire) |
| nom | name | CHAR(36) | Nom du client |
| pre | firstname | CHAR(30) | Prenom |
| sext | gender | CHAR(1) | Sexe (M/F) |
| dna | birth_date | DATE | Date de naissance |
| viln | birth_city | CHAR(30) | Ville de naissance |
| depn | birth_department | CHAR(30) | Departement de naissance |
| payn | birth_country | CHAR(3) | Pays de naissance |

#### Type Client
| tcli | client_type | CHAR(1) | Type client |

**Valeurs possibles pour tcli:**
- `1` = Particulier (personne physique)
- `2` = Societe (personne morale)
- `3` = Entreprise individuelle

#### Nationalite et Residence
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| nat | nationality | CHAR(3) | Code nationalite |
| res | residence_country | CHAR(3) | Code pays de residence |

#### Agence et Gestionnaire
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| age | agency_code | CHAR(5) | Code agence |
| ges | manager_code | CHAR(8) | Code gestionnaire |

#### Coordonnees
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| adr | address | CHAR(80) | Adresse complete |
| vil | city | CHAR(30) | Ville |
| dep | department | CHAR(30) | Departement |
| pay | country | CHAR(3) | Pays |
| cpo | postal_code | CHAR(10) | Code postal |
| tel | phone | CHAR(20) | Telephone |
| fax | fax | CHAR(20) | Fax |
| ema | email | CHAR(50) | Email |

#### Piece d'Identite
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| tid | id_type | CHAR(2) | Type de piece d'identite |
| nid | id_number | CHAR(20) | Numero de piece d'identite |
| did | id_issue_date | DATE | Date de delivrance |
| lid | id_issue_place | CHAR(30) | Lieu de delivrance |
| oid | id_issuing_authority | CHAR(30) | Autorite de delivrance |
| vid | id_expiry_date | DATE | Date d'expiration |

#### Informations Familiales
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| nmer | mother_name | CHAR(36) | Nom de la mere (pour detection doublons) |

#### Donnees Entreprise (tcli = 2 ou 3)
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| rso | company_name | CHAR(65) | Raison sociale |
| sig | trade_name | CHAR(40) | Sigle/Nom commercial |
| fju | legal_form | CHAR(4) | Forme juridique |
| nrc | trade_register_number | CHAR(20) | Numero registre de commerce |
| drc | trade_register_date | DATE | Date registre de commerce |
| lrc | trade_register_place | CHAR(30) | Lieu registre de commerce |
| cac | activity_code | CHAR(10) | Code activite |
| dco | creation_date | DATE | Date de creation |
| nco | employee_count | INTEGER | Nombre d'employes |
| cap | share_capital | DECIMAL | Capital social |
| tva | vat_number | CHAR(20) | Numero TVA |

#### Statut et Conformite
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| sta | status | CHAR(1) | Statut client |
| sta_fat | fatca_status | CHAR(1) | Statut FATCA |
| dat_fat | fatca_date | DATE | Date FATCA |
| ind_ppe | pep_indicator | CHAR(1) | Indicateur PPE (Personne Politiquement Exposee) |
| ind_gel | freeze_indicator | CHAR(1) | Indicateur de gel |

#### Dates Systeme
| Colonne CBS | Nom Application | Type | Description |
|-------------|-----------------|------|-------------|
| dou | opening_date | DATE | Date d'ouverture du compte |
| dmo | last_modified_date | DATE | Date de derniere modification |

## Detection d'Anomalies

L'application detecte automatiquement les anomalies suivantes depuis CBS avec niveaux de severite:

### Anomalies Critiques (CRITIQUE)
| Type d'Anomalie | Code | Condition |
|-----------------|------|-----------|
| Nom manquant | NOM_MANQUANT | `nom IS NULL OR TRIM(nom) = ''` |
| Piece identite manquante | PIECE_IDENTITE_MANQUANTE | `nid IS NULL OR TRIM(nid) = ''` |

### Anomalies Elevees (ELEVEE)
| Type d'Anomalie | Code | Condition |
|-----------------|------|-----------|
| Piece identite expiree | PIECE_IDENTITE_EXPIREE | `vid IS NOT NULL AND vid < TODAY` |
| Registre commerce manquant (entreprises) | REGISTRE_COMMERCE_MANQUANT | `tcli IN ('2', '3') AND (nrc IS NULL OR TRIM(nrc) = '')` |
| Raison sociale manquante (entreprises) | RAISON_SOCIALE_MANQUANTE | `tcli IN ('2', '3') AND (rso IS NULL OR TRIM(rso) = '')` |

### Anomalies Moyennes (MOYENNE)
| Type d'Anomalie | Code | Condition |
|-----------------|------|-----------|
| Prenom manquant (particuliers) | PRENOM_MANQUANT | `tcli = '1' AND (pre IS NULL OR TRIM(pre) = '')` |
| Adresse manquante | ADRESSE_MANQUANTE | `adr IS NULL OR TRIM(adr) = ''` |
| Date naissance manquante (particuliers) | DATE_NAISSANCE_MANQUANTE | `tcli = '1' AND dna IS NULL` |
| Nationalite manquante | NATIONALITE_MANQUANTE | `nat IS NULL OR TRIM(nat) = ''` |

### Anomalies Basses (BASSE)
| Type d'Anomalie | Code | Condition |
|-----------------|------|-----------|
| Telephone manquant | TELEPHONE_MANQUANT | `tel IS NULL OR TRIM(tel) = ''` |
| Email manquant | EMAIL_MANQUANT | `ema IS NULL OR TRIM(ema) = ''` |

## Nouveaux Endpoints API

### Detection de Doublons CBS
```
GET /api/informix/duplicates?limit=500
```
Detecte les doublons potentiels bases sur:
- Meme numero de piece d'identite (nid)
- Meme nom + prenom + date de naissance
- Meme nom + nom de la mere (nmer)

### Clients PEP (Personnes Politiquement Exposees)
```
GET /api/informix/pep?limit=500
```
Retourne les clients avec ind_ppe = 'O' ou 'Y' ou '1'

### Documents Expires
```
GET /api/informix/expired-documents?limit=500
```
Retourne les clients dont la piece d'identite est expiree (vid < TODAY)

### Statistiques par Agence
```
GET /api/informix/anomalies/by-agency
GET /api/informix/agency/{agencyCode}/statistics
GET /api/informix/agency/{agencyCode}/clients
```

### Statistiques Globales
```
GET /api/informix/statistics/global
```
Retourne: total clients, par type, FATCA, PEP, documents expires, US persons, anomalies

## Statuts FATCA

| Code | Signification |
|------|--------------|
| P | Pending - En attente de traitement |
| C | Compliant - Conforme |
| N | Non-Compliant - Non conforme |
| R | Review Required - Révision nécessaire |

## Test de la Connexion

### Via cURL
```bash
curl -X GET "http://localhost:8080/api/informix/test-connection" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### Via l'Application
1. Connectez-vous en tant qu'Admin
2. Allez dans "Configuration" > "Connexion CBS"
3. Cliquez sur "Tester la connexion"

### Réponse Attendue
```json
{
  "success": true,
  "data": {
    "connected": true,
    "message": "Connexion Informix CBS réussie",
    "timestamp": "2026-01-09T12:00:00",
    "totalClients": 125000
  }
}
```

## Dépannage

### Erreur: Connection refused
```
Cause: Le serveur Informix n'est pas accessible
Solution:
1. Vérifiez l'IP et le port: telnet 10.3.0.66 1526
2. Vérifiez le firewall
3. Vérifiez que le service Informix est démarré
```

### Erreur: Authentication failed
```
Cause: Credentials incorrects
Solution:
1. Vérifiez INFORMIX_USER et INFORMIX_PASSWORD dans .env
2. Testez la connexion manuellement avec dbaccess ou un client SQL
```

### Erreur: Database not found
```
Cause: Le nom de la base est incorrect
Solution:
1. Vérifiez INFORMIX_DATABASE dans .env
2. Vérifiez que la base bdmsa existe sur le serveur
```

### Erreur: Table bkcli not found
```
Cause: Le schéma CBS est différent
Solution:
1. Vérifiez les noms des tables dans votre CBS
2. Adaptez les requêtes SQL dans InformixRepository.java
```

### Erreur: Feature disabled
```
Cause: L'intégration Informix est désactivée
Solution:
1. Définissez FEATURE_INFORMIX=true dans .env
2. Redémarrez le backend Spring Boot
```

## Personnalisation des Requêtes

### Modifier les Colonnes CBS

Éditez `backend-java/src/main/java/com/bsic/dataqualitybackend/repository/informix/InformixRepository.java`:

```java
public Map<String, Object> getClientById(String clientId) {
    String sql = """
        SELECT FIRST 1
            cli as client_id,
            nom as name,
            pre as firstname,
            // Ajoutez vos colonnes ici
            votre_colonne as alias
        FROM bkcli
        WHERE cli = ?
    """;
    // ...
}
```

### Ajouter de Nouvelles Règles de Détection

Modifiez la méthode `getAnomalousClients()`:

```java
public List<Map<String, Object>> getAnomalousClients(int limit) {
    String sql = """
        SELECT FIRST ?
            cli as client_id,
            CASE
                WHEN votre_condition THEN 'Votre anomalie'
                // Ajoutez vos règles
                ELSE 'Autre'
            END as anomaly_type
        FROM bkcli
        WHERE votre_condition_filtre
    """;
    // ...
}
```

## Sécurité

### Recommandations
1. **Utilisateur en lecture seule**: Créez un utilisateur Informix avec uniquement les droits SELECT
2. **Connexion sécurisée**: Utilisez SSL/TLS si disponible
3. **Pool de connexions**: Les paramètres HikariCP limitent les connexions simultanées
4. **Audit**: Toutes les requêtes CBS sont loggées

### Configuration Utilisateur CBS (Exemple)
```sql
-- Sur le serveur Informix
CREATE USER bdqm_readonly WITH PASSWORD 'secure_password';
GRANT SELECT ON bkcli TO bdqm_readonly;
GRANT CONNECT TO bdqm_readonly;
```

## Performance

### Pool de Connexions
- Maximum: 10 connexions
- Minimum idle: 2 connexions
- Timeout: 30 secondes
- Lifetime: 30 minutes

### Optimisation des Requêtes
- Utilisez `SELECT FIRST ?` pour limiter les résultats
- Créez des index sur les colonnes fréquemment filtrées
- Évitez les `SELECT *`

## Support

Pour toute question sur la configuration Informix:
- Email: support-tech@bsic.ci
- Documentation: Ce fichier + JDBC_INFORMIX_SETUP.md
- Logs: `backend-java/logs/application.log`

---

**Version**: 2.1.0
**Date**: Janvier 2026
**Statut**: Production Ready
