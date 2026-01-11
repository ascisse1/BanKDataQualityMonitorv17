# BSIC Data Quality Platform - Docker Deployment Guide

Complete guide for running the entire BSIC Data Quality Platform using Docker.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Architecture](#architecture)
4. [Services](#services)
5. [Configuration](#configuration)
6. [Management Scripts](#management-scripts)
7. [Development vs Production](#development-vs-production)
8. [Troubleshooting](#troubleshooting)
9. [Backup and Restore](#backup-and-restore)
10. [Advanced Configuration](#advanced-configuration)

---

## Prerequisites

Before starting, ensure you have the following installed:

- **Docker Engine**: Version 20.10 or higher
  - [Install Docker](https://docs.docker.com/get-docker/)

- **Docker Compose**: Version 2.0 or higher
  - [Install Docker Compose](https://docs.docker.com/compose/install/)

- **System Requirements**:
  - Minimum 8GB RAM
  - 20GB free disk space
  - CPU with 4+ cores recommended

Verify installations:
```bash
docker --version
docker-compose --version
```

---

## Quick Start

### 1. Clone and Configure

```bash
# Navigate to project directory
cd /path/to/bsic-data-quality

# Copy environment file
cp .env.example .env

# Review and update .env if needed
nano .env
```

### 2. Start Services

**Development Mode:**
```bash
./docker-start.sh dev
```

**Production Mode:**
```bash
./docker-start.sh prod
```

### 3. Access the Application

Once all services are running:

| Service | URL | Default Credentials |
|---------|-----|---------------------|
| Frontend | http://localhost | admin / admin123 |
| Backend API | http://localhost:8080 | - |
| Keycloak | http://localhost:8180 | admin / admin |
| Grafana | http://localhost:3000 | admin / admin |
| Prometheus | http://localhost:9090 | - |

---

## Architecture

### Container Services

The platform consists of 8 containerized services:

```
┌─────────────────────────────────────────────────────┐
│                    Frontend (Nginx)                  │
│                   Port: 80/443                       │
└──────────────────┬──────────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────────┐
│             Backend (Spring Boot)                    │
│                  Port: 8080                          │
└─┬────────┬──────┬────────┬──────────────────────────┘
  │        │      │        │
  │        │      │        │
┌─▼───┐ ┌─▼──┐ ┌─▼────┐ ┌─▼────────┐
│MySQL│ │Redis│ │Keycloak│ │Prometheus│
│3306 │ │6379│ │  8180  │ │   9090   │
└─────┘ └────┘ └─┬──────┘ └─────┬────┘
                 │                │
           ┌─────▼──────┐   ┌────▼────┐
           │PostgreSQL  │   │ Grafana │
           │   5432     │   │  3000   │
           └────────────┘   └─────────┘
```

### Network

All services communicate through a dedicated Docker network: `bsic-network`

### Data Persistence

Data is persisted using Docker volumes:
- `mysql-data`: Application database
- `postgres-keycloak-data`: Authentication data
- `redis-data`: Cache data
- `grafana-data`: Monitoring dashboards
- `prometheus-data`: Metrics data
- `backend-logs`: Application logs

---

## Services

### 1. MySQL (Application Database)
- **Image**: mysql:8.0
- **Port**: 3306
- **Purpose**: Stores application data
- **Health Check**: mysqladmin ping

### 2. PostgreSQL (Keycloak)
- **Image**: postgres:15-alpine
- **Port**: 5433 (internal: 5432)
- **Purpose**: Keycloak authentication data
- **Health Check**: pg_isready

### 3. Keycloak (Authentication)
- **Image**: quay.io/keycloak/keycloak:23.0
- **Port**: 8180
- **Purpose**: Identity and access management
- **Health Check**: /health/ready endpoint

### 4. Redis (Cache)
- **Image**: redis:7-alpine
- **Port**: 6379
- **Purpose**: Caching and session storage
- **Health Check**: redis-cli ping

### 5. Backend (Spring Boot)
- **Custom Build**: Java 17 with Maven
- **Port**: 8080 (Debug: 5005)
- **Purpose**: REST API and business logic
- **Health Check**: /actuator/health

### 6. Frontend (React + Nginx)
- **Custom Build**: Node 20 + Nginx
- **Port**: 80 (Production: 443)
- **Purpose**: User interface
- **Health Check**: HTTP GET /

### 7. Prometheus (Metrics)
- **Image**: prom/prometheus:latest
- **Port**: 9090
- **Purpose**: Metrics collection
- **Health Check**: /-/healthy

### 8. Grafana (Dashboards)
- **Image**: grafana/grafana:latest
- **Port**: 3000
- **Purpose**: Metrics visualization
- **Depends On**: Prometheus

---

## Configuration

### Environment Variables

All configuration is managed through the `.env` file. Key variables:

#### Database Configuration
```env
DB_NAME=bank_data_quality
DB_USER=bsic_user
DB_PASSWORD=bsic_password
```

#### Security
```env
JWT_SECRET=your_base64_encoded_secret
KEYCLOAK_ADMIN_PASSWORD=secure_password
```

#### Feature Flags
```env
FEATURE_WORKFLOW=true
FEATURE_RPA=true
FEATURE_LDAP=false
FEATURE_KPI=true
```

See `.env.example` for complete documentation of all variables.

---

## Management Scripts

### Start Services
```bash
./docker-start.sh [dev|prod]
```
- Creates `.env` from example if missing
- Builds and starts all containers
- Shows service status and access URLs

### Stop Services
```bash
./docker-stop.sh
```
- Gracefully stops all containers
- Preserves data volumes

**Remove All Data:**
```bash
./docker-stop.sh --volumes
```
⚠️ WARNING: This permanently deletes all data!

### Rebuild Services
```bash
./docker-rebuild.sh [dev|prod]
```
- Stops containers
- Removes old images
- Rebuilds from scratch (no cache)
- Starts services

### View Logs
```bash
# View all logs
./docker-logs.sh

# View specific service
./docker-logs.sh backend
./docker-logs.sh frontend
./docker-logs.sh keycloak
```

### Backup Data
```bash
./docker-backup.sh
```
- Creates timestamped backup
- Exports MySQL database
- Exports PostgreSQL database
- Backs up Redis data
- Compresses to tar.gz

Backups are stored in: `./backups/YYYYMMDD_HHMMSS.tar.gz`

---

## Development vs Production

### Development Mode

```bash
./docker-start.sh dev
```

**Features:**
- Debug logging enabled
- Hot reload for backend (port 5005)
- Keycloak in dev mode
- All ports exposed for debugging
- Minimal resource limits
- Simplified security

**Configuration:** `docker-compose.dev.yml`

### Production Mode

```bash
./docker-start.sh prod
```

**Features:**
- Optimized JVM settings
- SSL/TLS enabled
- Strict security headers
- Resource limits enforced
- Internal services not exposed
- Production-ready Keycloak

**Configuration:** `docker-compose.prod.yml`

---

## Troubleshooting

### Check Service Status

```bash
docker-compose ps
```

### View Container Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend

# Last 100 lines
docker-compose logs --tail=100 mysql
```

### Access Container Shell

```bash
# Backend
docker exec -it bsic-backend sh

# MySQL
docker exec -it bsic-mysql mysql -u root -p

# Redis
docker exec -it bsic-redis redis-cli
```

### Common Issues

#### Port Already in Use
```bash
# Find process using port 8080
lsof -i :8080

# Kill process
kill -9 <PID>
```

#### Services Not Starting
```bash
# Check Docker daemon
sudo systemctl status docker

# Restart Docker
sudo systemctl restart docker

# Clean up containers
docker-compose down --volumes
docker system prune -a
```

#### Database Connection Failed
```bash
# Check MySQL health
docker exec bsic-mysql mysqladmin ping -h localhost -u root -p

# Restart MySQL
docker-compose restart mysql

# Check logs
docker-compose logs mysql
```

#### Out of Disk Space
```bash
# Check Docker disk usage
docker system df

# Clean up unused resources
docker system prune -a --volumes
```

---

## Backup and Restore

### Automatic Backup

```bash
./docker-backup.sh
```

Creates backup containing:
- MySQL database dump
- PostgreSQL database dump
- Redis data
- Configuration files
- Backup metadata

### Manual Restore

1. **Stop Services**
```bash
./docker-stop.sh
```

2. **Extract Backup**
```bash
tar -xzf backups/20240101_120000.tar.gz -C backups/
```

3. **Start Services**
```bash
./docker-start.sh dev
```

4. **Restore MySQL**
```bash
cat backups/20240101_120000/mysql_backup.sql | \
  docker exec -i bsic-mysql mysql -u bsic_user -p bank_data_quality
```

5. **Restore PostgreSQL**
```bash
cat backups/20240101_120000/postgres_keycloak_backup.sql | \
  docker exec -i bsic-postgres-keycloak psql -U keycloak keycloak
```

### Scheduled Backups

Add to crontab for daily backups at 2 AM:
```bash
0 2 * * * cd /path/to/project && ./docker-backup.sh >> /var/log/bsic-backup.log 2>&1
```

---

## Advanced Configuration

### Custom Ports

Edit `.env` file:
```env
FRONTEND_PORT=8000
BACKEND_PORT=8081
KEYCLOAK_PORT=8280
```

### Resource Limits

Edit `docker-compose.prod.yml`:
```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          cpus: '4'
          memory: 4G
```

### SSL/TLS Configuration

1. **Generate Certificates**
```bash
mkdir -p certs/nginx
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout certs/nginx/key.pem \
  -out certs/nginx/cert.pem
```

2. **Update nginx.conf**
Add SSL configuration block

3. **Update docker-compose.prod.yml**
Mount certificates volume

### Custom Networks

```yaml
networks:
  bsic-network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.28.0.0/16
```

### Monitoring Alerts

Configure in `monitoring/prometheus.yml`:
```yaml
alerting:
  alertmanagers:
    - static_configs:
        - targets: ['alertmanager:9093']
```

---

## Performance Tuning

### MySQL Optimization

```yaml
mysql:
  command: >
    --max_connections=200
    --innodb_buffer_pool_size=1G
    --innodb_log_file_size=256M
```

### JVM Tuning

```env
JAVA_OPTS=-Xmx2048m -Xms1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200
```

### Redis Configuration

```yaml
redis:
  command: >
    redis-server
    --maxmemory 512mb
    --maxmemory-policy allkeys-lru
```

---

## Security Best Practices

1. **Change Default Passwords**
   - Update all passwords in `.env`
   - Generate strong JWT secret

2. **Use Docker Secrets** (Production)
```bash
echo "my_secret_password" | docker secret create db_password -
```

3. **Enable HTTPS**
   - Install SSL certificates
   - Configure nginx for HTTPS
   - Redirect HTTP to HTTPS

4. **Network Isolation**
   - Don't expose database ports in production
   - Use internal network for service communication

5. **Regular Updates**
```bash
docker-compose pull
./docker-rebuild.sh prod
```

---

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [Keycloak Documentation](https://www.keycloak.org/documentation)
- [Spring Boot Docker Guide](https://spring.io/guides/gs/spring-boot-docker/)

---

## Support

For issues or questions:
1. Check troubleshooting section
2. Review container logs
3. Consult architecture documentation
4. Contact system administrator

---

**Version**: 1.0
**Last Updated**: 2024
**Maintainer**: BSIC IT Team
