# Migration vers Docker - Guide Complet

## Résumé de la Migration

Votre application BSIC Data Quality a été **entièrement dockerisée**. Tous les composants sont maintenant conteneurisés et orchestrés via Docker Compose.

## Ce qui a changé

### Avant (Installation locale)
- ❌ Installation manuelle de Node.js, Java, MySQL, etc.
- ❌ Configuration système complexe
- ❌ Différences entre environnements
- ❌ Déploiement compliqué
- ❌ Backup/restore manuel

### Après (Docker)
- ✅ Une seule commande pour tout démarrer
- ✅ Environnement identique partout
- ✅ Isolation complète des services
- ✅ Déploiement simplifié
- ✅ Backup/restore automatisé

## Structure des Fichiers Créés

```
📁 project/
├── 🐳 docker-compose.yml           # Configuration principale
├── 🐳 docker-compose.dev.yml       # Surcharges développement
├── 🐳 docker-compose.prod.yml      # Surcharges production
├── ⚙️  .env.example                 # Template de configuration
├── 🐳 Dockerfile.frontend          # Build du frontend
├── 📝 nginx.conf                    # Configuration nginx
├── 📝 .dockerignore                 # Fichiers à exclure
│
├── 📁 backend-java/
│   ├── 🐳 Dockerfile                # Build du backend
│   └── 📝 .dockerignore             # Fichiers à exclure
│
├── 📁 keycloak/
│   └── 📝 realm-export.json         # Configuration Keycloak
│
├── 📁 scripts/
│   └── 📝 init-mysql.sql            # Initialisation MySQL
│
├── 📁 backups/                      # Sauvegardes automatiques
│
├── 🔧 Scripts de gestion:
├── 🚀 docker-start.sh               # Démarrer tout
├── 🛑 docker-stop.sh                # Arrêter tout
├── 🔄 docker-rebuild.sh             # Reconstruire
├── 💾 docker-backup.sh              # Sauvegarder
├── 📋 docker-logs.sh                # Voir les logs
│
└── 📚 Documentation:
    ├── 📖 DOCKER_README.md          # Documentation complète
    ├── ⚡ DOCKER_QUICKSTART.md      # Démarrage rapide
    ├── 🏗️  DOCKER_ARCHITECTURE.md   # Architecture détaillée
    └── 🔄 MIGRATION_DOCKER.md       # Ce fichier
```

## Services Dockerisés

| Service | Image | Port | Description |
|---------|-------|------|-------------|
| **Frontend** | Custom (Node + Nginx) | 80 | Interface React |
| **Backend** | Custom (Java 17) | 8080 | API Spring Boot |
| **MySQL** | mysql:8.0 | 3306 | Base de données |
| **PostgreSQL** | postgres:15-alpine | 5433 | Base Keycloak |
| **Keycloak** | keycloak:23.0 | 8180 | Authentification |
| **Redis** | redis:7-alpine | 6379 | Cache |
| **Prometheus** | prom/prometheus | 9090 | Métriques |
| **Grafana** | grafana/grafana | 3000 | Dashboards |

## Démarrage Rapide

### 1. Configuration initiale (une seule fois)

```bash
# Copier le fichier de configuration
cp .env.example .env

# Optionnel: personnaliser les variables
nano .env
```

### 2. Démarrer l'application

```bash
# Mode développement
./docker-start.sh dev

# Mode production
./docker-start.sh prod
```

C'est tout ! L'application démarre automatiquement avec tous les services.

### 3. Accéder à l'application

Attendez 1-2 minutes que tous les services démarrent, puis:

- **Application**: http://localhost
- **Keycloak Admin**: http://localhost:8180
- **Grafana**: http://localhost:3000
- **Prometheus**: http://localhost:9090

### Identifiants par défaut

- **Admin**: `admin` / `admin123`
- **Auditeur**: `auditor` / `auditor123`
- **Utilisateur Agence**: `agency001` / `agency123`

## Commandes Essentielles

### Gestion des services

```bash
# Démarrer
./docker-start.sh dev

# Arrêter
./docker-stop.sh

# Arrêter et supprimer les données
./docker-stop.sh --volumes

# Reconstruire après modification du code
./docker-rebuild.sh dev
```

### Logs et débogage

```bash
# Voir tous les logs
./docker-logs.sh

# Voir les logs d'un service spécifique
./docker-logs.sh backend
./docker-logs.sh frontend
./docker-logs.sh mysql

# Voir le statut des services
docker-compose ps
```

### Backup et restore

```bash
# Créer un backup
./docker-backup.sh

# Les backups sont dans backups/YYYYMMDD_HHMMSS.tar.gz
```

### Accès aux conteneurs

```bash
# Shell backend
docker exec -it bsic-backend sh

# MySQL
docker exec -it bsic-mysql mysql -u bsic_user -p

# Redis
docker exec -it bsic-redis redis-cli

# Voir les logs en direct
docker-compose logs -f backend
```

## Migration depuis Installation Locale

### 1. Exporter les données existantes

```bash
# MySQL
mysqldump -u root -p bank_data_quality > backup_local.sql
```

### 2. Démarrer Docker

```bash
./docker-start.sh dev
```

### 3. Importer les données

```bash
cat backup_local.sql | docker exec -i bsic-mysql mysql -u bsic_user -pbsic_password bank_data_quality
```

### 4. Vérifier le fonctionnement

```bash
# Vérifier les services
docker-compose ps

# Tester l'application
curl http://localhost:8080/actuator/health
```

## Développement avec Docker

### Modification du code

#### Frontend
```bash
# 1. Modifier le code dans src/
# 2. Reconstruire
./docker-rebuild.sh dev
```

#### Backend
```bash
# 1. Modifier le code dans backend-java/src/
# 2. Reconstruire
./docker-rebuild.sh dev
```

### Debug

Le backend expose le port 5005 en mode dev pour le débogage:

```bash
# Dans votre IDE (IntelliJ, Eclipse, VS Code)
# Configuration de debug distant:
# Host: localhost
# Port: 5005
```

### Logs en temps réel

```bash
# Suivre les logs pendant le développement
./docker-logs.sh backend
```

## Production

### Configuration

1. **Générer des secrets sécurisés**:
```bash
# JWT Secret
echo -n "votre-secret-super-securise" | base64

# Mots de passe
openssl rand -base64 32
```

2. **Modifier .env**:
```env
SPRING_PROFILES_ACTIVE=prod
DB_PASSWORD=mot_de_passe_securise
JWT_SECRET=secret_base64_genere
REDIS_PASSWORD=mot_de_passe_redis
```

3. **Certificats SSL** (optionnel):
```bash
mkdir -p certs/nginx
# Copier vos certificats dans certs/nginx/
```

### Déploiement

```bash
# Démarrer en production
./docker-start.sh prod

# Vérifier
docker-compose ps
curl https://votre-domaine.com
```

### Monitoring

- **Grafana**: http://votre-domaine.com:3000
- **Prometheus**: http://votre-domaine.com:9090

## Maintenance

### Backups automatiques

Ajouter au crontab:
```bash
# Backup quotidien à 2h du matin
0 2 * * * cd /chemin/vers/projet && ./docker-backup.sh >> /var/log/bsic-backup.log 2>&1

# Nettoyage des anciens backups (garder 30 jours)
0 3 * * * find /chemin/vers/projet/backups -name "*.tar.gz" -mtime +30 -delete
```

### Mises à jour

```bash
# 1. Backup
./docker-backup.sh

# 2. Arrêter
./docker-stop.sh

# 3. Pull images
docker-compose pull

# 4. Reconstruire
./docker-rebuild.sh prod

# 5. Vérifier
docker-compose ps
```

### Surveillance

```bash
# Ressources utilisées
docker stats

# Espace disque
docker system df

# Nettoyer (attention!)
docker system prune -a
```

## Dépannage

### Les services ne démarrent pas

```bash
# Voir les logs
docker-compose logs

# Vérifier les ports
netstat -tulpn | grep LISTEN

# Redémarrer Docker
sudo systemctl restart docker
```

### Erreur de connexion base de données

```bash
# Vérifier que MySQL est démarré
docker-compose ps mysql

# Tester la connexion
docker exec bsic-mysql mysqladmin ping -h localhost -u root -p

# Voir les logs MySQL
docker-compose logs mysql
```

### Manque d'espace disque

```bash
# Voir l'utilisation
docker system df

# Nettoyer
docker system prune -a --volumes
```

### Conflit de ports

Modifier les ports dans `.env`:
```env
FRONTEND_PORT=8000
BACKEND_PORT=8081
MYSQL_PORT=3307
```

## Avantages de la Dockerisation

### Pour le développement
- ✅ Installation en 5 minutes
- ✅ Environnement identique pour toute l'équipe
- ✅ Pas de conflit avec d'autres projets
- ✅ Facile de réinitialiser

### Pour le déploiement
- ✅ Déploiement reproductible
- ✅ Rollback facile
- ✅ Scaling simplifié
- ✅ Portable (cloud, serveur, local)

### Pour la maintenance
- ✅ Backup/restore automatisé
- ✅ Monitoring intégré
- ✅ Logs centralisés
- ✅ Mises à jour contrôlées

## Ressources

### Documentation
- [DOCKER_QUICKSTART.md](./DOCKER_QUICKSTART.md) - Démarrage en 5 min
- [DOCKER_README.md](./DOCKER_README.md) - Documentation complète
- [DOCKER_ARCHITECTURE.md](./DOCKER_ARCHITECTURE.md) - Architecture détaillée

### Support
- Documentation Docker: https://docs.docker.com
- Documentation Keycloak: https://www.keycloak.org/docs
- Documentation Spring Boot: https://spring.io/guides

## Prochaines Étapes

1. ✅ Tester en développement
2. ✅ Configurer les variables de production
3. ✅ Mettre en place les backups automatiques
4. ✅ Configurer SSL/TLS
5. ✅ Déployer en production
6. ✅ Mettre en place le monitoring

## Questions Fréquentes

### Puis-je utiliser ma base MySQL existante?
Oui, modifiez `DB_HOST` dans `.env` pour pointer vers votre serveur MySQL existant.

### Comment accéder à la base de données depuis l'extérieur?
Les ports sont exposés. Utilisez:
- MySQL: `localhost:3306`
- PostgreSQL: `localhost:5433`

### Les données sont-elles persistées?
Oui, via les volumes Docker. Même après redémarrage, les données sont conservées.

### Comment changer les mots de passe?
Modifiez `.env` puis redémarrez avec `./docker-rebuild.sh`

### Puis-je utiliser Docker Compose v1?
Oui, remplacez `docker-compose` par `docker compose` (sans tiret)

---

**Félicitations! Votre application est maintenant entièrement dockerisée! 🐳🎉**

Pour démarrer: `./docker-start.sh dev`
