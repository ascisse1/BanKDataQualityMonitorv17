# Architecture Dual DataSource - Implémentée

## ✅ Réorganisation Complétée

### Structure des Packages

```
com.bsic.dataqualitybackend.model
├── enums/              # Énumérations partagées (AnomalyStatus, UserRole, etc.)
├── mysql/              # Entités MySQL (Authentification & Workflow)
│   ├── User.java
│   ├── Ticket.java
│   ├── TicketComment.java
│   ├── TicketDocument.java
│   ├── TicketHistory.java
│   ├── TicketIncident.java
│   ├── ValidationRule.java
│   ├── RpaJob.java
│   └── Kpi.java
└── informix/           # Entités Informix (Données Métier CBS)
    ├── Anomaly.java
    ├── FatcaClient.java
    ├── Agency.java
    ├── Client.java
    ├── CorrectionStats.java
    └── DataLoadHistory.java

com.bsic.dataqualitybackend.repository
├── mysql/              # Repositories MySQL
│   ├── UserRepository.java
│   ├── TicketRepository.java
│   ├── TicketCommentRepository.java
│   ├── TicketDocumentRepository.java
│   ├── TicketHistoryRepository.java
│   ├── TicketIncidentRepository.java
│   ├── ValidationRuleRepository.java
│   ├── RpaJobRepository.java
│   └── KpiRepository.java
└── informix/           # Repositories Informix
    ├── AnomalyRepository.java
    ├── FatcaClientRepository.java
    ├── AgencyRepository.java
    ├── ClientRepository.java
    ├── CorrectionStatsRepository.java
    ├── DataLoadHistoryRepository.java
    └── InformixRepository.java
```

### Configuration DataSource

**MySQL (Primary)**
- EntityManager: `mysqlEntityManagerFactory`
- TransactionManager: `mysqlTransactionManager`
- Entités: `com.bsic.dataqualitybackend.model.mysql`
- Repositories: `com.bsic.dataqualitybackend.repository.mysql`
- Usage: Authentification, Tickets, KPIs, RPA Jobs

**Informix (Secondary - Read-Only)**
- EntityManager: `informixEntityManagerFactory`
- TransactionManager: `informixTransactionManager`
- Entités: `com.bsic.dataqualitybackend.model.informix`
- Repositories: `com.bsic.dataqualitybackend.repository.informix`
- Usage: Anomalies, FATCA, Données CBS

## 🔧 Problèmes Restants à Résoudre

### 1. Erreurs de Compilation Lombok

**Problème**: Le compilateur ne trouve pas les getters/setters générés par Lombok
```
cannot find symbol: method getEmail()
cannot find symbol: method setPasswordHash(String)
```

**Solution**: S'assurer que:
- Lombok est bien dans le classpath
- Les annotations `@Data` sont présentes sur toutes les entités
- Maven nettoie le projet: `mvn clean compile`

### 2. Annotations `@Slf4j` Manquantes

**Classes à vérifier**:
- UserService (✓ présente)
- WorkflowService (✓ présente)
- TicketService (✓ présente)
- RequestValidationDelegate

### 3. Import de Client dans TicketService

**Status**: ✅ Corrigé
```java
import com.bsic.dataqualitybackend.model.informix.Client;
```

## 📋 Checklist de Démarrage

1. ✅ Réorganiser les entités en `model.mysql` et `model.informix`
2. ✅ Réorganiser les repositories en `repository.mysql` et `repository.informix`
3. ✅ Mettre à jour tous les imports dans les Services
4. ✅ Mettre à jour tous les imports dans les Controllers
5. ✅ Mettre à jour tous les imports dans les Workflow Delegates
6. ⏳ Compiler avec `mvn clean compile`
7. ⏳ Tester le démarrage avec `mvn spring-boot:run`

## 🎯 Avantages de l'Architecture

1. **Séparation claire des responsabilités**
   - MySQL: Données applicatives (auth, workflow)
   - Informix: Données métier (CBS, core banking)

2. **Performance améliorée**
   - Connexions dédiées par datasource
   - Pools de connexions séparés
   - Pas de contention entre auth et données métier

3. **Sécurité renforcée**
   - Informix en read-only pour l'application
   - Seul le RPA peut écrire dans CBS
   - Audit trail dans MySQL

4. **Maintenance simplifiée**
   - Code organisé par domaine
   - Tests unitaires plus faciles
   - Migration progressive possible

## 🚀 Prochaines Étapes

1. Résoudre les erreurs Lombok (recompiler avec `mvn clean compile`)
2. Vérifier la configuration des datasources dans `application.yml`
3. Tester les endpoints REST
4. Valider l'authentification Keycloak
5. Tester la réconciliation CBS via Informix

## 📝 Notes Importantes

- **NEVER** écrire dans Informix depuis l'application
- **ALWAYS** utiliser les transactions appropriées pour MySQL
- **CHECK** que les entités ont les bons `@Table(name="...")` pour correspondre aux tables existantes
- **VERIFY** que les repositories utilisent le bon EntityManager

## 🔗 Références

- Configuration: `src/main/java/com/bsic/dataqualitybackend/config/`
  - `MySqlDbConfig.java`
  - `InformixDbConfig.java`
  - `DataSourceConfig.java`
- Properties: `src/main/resources/application.yml`
