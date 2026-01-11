# BSIC Data Quality Platform - Docker Architecture

## Overview

This document describes the complete Docker architecture for the BSIC Data Quality Platform.

## File Structure

```
project/
├── docker-compose.yml              # Base configuration for all services
├── docker-compose.dev.yml          # Development overrides
├── docker-compose.prod.yml         # Production overrides
├── .env.example                    # Environment variables template
├── Dockerfile.frontend             # Frontend build configuration
├── nginx.conf                      # Nginx configuration for frontend
├── .dockerignore                   # Frontend files to exclude
│
├── backend-java/
│   ├── Dockerfile                  # Backend build configuration
│   └── .dockerignore               # Backend files to exclude
│
├── keycloak/
│   └── realm-export.json           # Keycloak realm configuration
│
├── scripts/
│   └── init-mysql.sql              # MySQL initialization script
│
├── monitoring/
│   ├── prometheus.yml              # Prometheus configuration
│   └── grafana/                    # Grafana dashboards
│
├── Management Scripts:
├── docker-start.sh                 # Start all services
├── docker-stop.sh                  # Stop all services
├── docker-rebuild.sh               # Rebuild and restart
├── docker-backup.sh                # Backup databases
├── docker-logs.sh                  # View logs
│
└── Documentation:
    ├── DOCKER_README.md            # Complete documentation
    ├── DOCKER_QUICKSTART.md        # Quick start guide
    └── DOCKER_ARCHITECTURE.md      # This file
```

## Service Architecture

### Frontend Service (Nginx + React)

**Build Process:**
1. Stage 1: Node.js 20 Alpine
   - Install npm dependencies
   - Build React application with Vite
   - Output to `/app/dist`

2. Stage 2: Nginx Alpine
   - Copy built files to `/usr/share/nginx/html`
   - Configure nginx for SPA routing
   - Set up reverse proxy for API calls
   - Enable gzip compression
   - Add security headers

**Configuration:**
- Serves static files from build
- Proxies `/api` requests to backend
- Proxies `/auth` requests to Keycloak
- Fallback to `index.html` for client-side routing

### Backend Service (Spring Boot)

**Build Process:**
1. Stage 1: Maven 3.9 + Eclipse Temurin 17
   - Download dependencies
   - Compile Java source code
   - Package to JAR file
   - Skip tests for faster build

2. Stage 2: Eclipse Temurin 17 JRE Alpine
   - Copy JAR from build stage
   - Create non-root user
   - Configure JVM options
   - Set up health checks

**Configuration:**
- Connects to MySQL for data
- Connects to Redis for caching
- Integrates with Keycloak for auth
- Connects to Informix (external CBS)
- Exposes Actuator endpoints for monitoring

### Database Services

**MySQL:**
- Application data storage
- Initialized with `init-mysql.sql`
- Persistent volume: `mysql-data`
- Character set: utf8mb4
- Health check: `mysqladmin ping`

**PostgreSQL:**
- Keycloak database
- Persistent volume: `postgres-keycloak-data`
- Health check: `pg_isready`

**Redis:**
- Caching layer
- Session storage
- Persistent volume: `redis-data`
- AOF persistence enabled
- Optional password protection

### Authentication Service (Keycloak)

**Configuration:**
- Connects to PostgreSQL
- Imports realm from `realm-export.json`
- Realm: `bsic`
- Clients: `bsic-frontend`, `bsic-backend`
- Roles: ADMIN, AUDITOR, AGENCY_USER, USER
- Pre-configured test users

**Features:**
- Single Sign-On (SSO)
- OAuth2/OpenID Connect
- Role-based access control
- Session management
- Brute force protection

### Monitoring Services

**Prometheus:**
- Scrapes metrics from:
  - Spring Boot backend (`/actuator/prometheus`)
  - MySQL
  - Redis
  - Keycloak
- Retention: 30 days (production)
- Persistent volume: `prometheus-data`

**Grafana:**
- Visualizes Prometheus metrics
- Pre-configured data sources
- Custom dashboards
- Persistent volume: `grafana-data`

## Network Architecture

### Docker Network: `bsic-network`

All services communicate through a dedicated bridge network:

```
┌─────────────────────────────────────────┐
│         External Access (Host)          │
└──────────┬──────────────────────────────┘
           │
           │ Port Mappings:
           │ 80 → frontend:80
           │ 8080 → backend:8080
           │ 8180 → keycloak:8080
           │ 3000 → grafana:3000
           │ 9090 → prometheus:9090
           │
┌──────────▼──────────────────────────────┐
│         Docker Network (bridge)         │
│              bsic-network               │
├─────────────────────────────────────────┤
│                                         │
│  Services communicate by name:          │
│  - frontend → backend:8080              │
│  - backend → mysql:3306                 │
│  - backend → redis:6379                 │
│  - backend → keycloak:8080              │
│  - keycloak → postgres-keycloak:5432    │
│  - prometheus → backend:8080            │
│  - grafana → prometheus:9090            │
│                                         │
└─────────────────────────────────────────┘
```

### DNS Resolution

Docker provides automatic DNS resolution:
- Service name = hostname
- Example: `backend` resolves to backend container IP
- No need for static IPs

## Data Persistence

### Docker Volumes

| Volume | Purpose | Backup Priority |
|--------|---------|-----------------|
| `mysql-data` | Application database | Critical |
| `postgres-keycloak-data` | Authentication data | Critical |
| `redis-data` | Cache (can regenerate) | Low |
| `backend-logs` | Application logs | Medium |
| `grafana-data` | Dashboards | Low |
| `prometheus-data` | Metrics history | Low |

### Backup Strategy

**Automated Backup:**
```bash
./docker-backup.sh
```

Creates timestamped archives containing:
1. MySQL dump (SQL format)
2. PostgreSQL dump (SQL format)
3. Redis snapshot
4. Configuration files

**Storage:**
- Location: `./backups/`
- Format: `YYYYMMDD_HHMMSS.tar.gz`
- Compressed for efficiency

## Environment Configuration

### Variable Hierarchy

1. **Default values** in `docker-compose.yml`
2. **Environment-specific** in `.env` file
3. **Override files** (`docker-compose.dev.yml` or `docker-compose.prod.yml`)

### Configuration Flow

```
.env.example (template)
    ↓ (copy)
.env (customized)
    ↓ (loaded by)
docker-compose.yml (base)
    ↓ (merged with)
docker-compose.dev.yml OR docker-compose.prod.yml
    ↓ (creates)
Running Containers
```

## Development vs Production

### Development Mode

**Characteristics:**
- Hot reload enabled
- Debug ports exposed
- Verbose logging
- Keycloak dev mode
- No resource limits
- All services accessible

**Command:**
```bash
./docker-start.sh dev
```

### Production Mode

**Characteristics:**
- Optimized builds
- Resource limits enforced
- Minimal logging
- SSL/TLS enabled
- Keycloak production mode
- Internal services isolated

**Command:**
```bash
./docker-start.sh prod
```

## Health Checks

Each service implements health checks:

| Service | Check Method | Interval |
|---------|--------------|----------|
| MySQL | `mysqladmin ping` | 10s |
| PostgreSQL | `pg_isready` | 10s |
| Redis | `redis-cli ping` | 10s |
| Backend | `/actuator/health` | 30s |
| Keycloak | `/health/ready` | 30s |
| Frontend | `curl /` | 30s |
| Prometheus | `/-/healthy` | 30s |

### Dependency Management

Services start in order based on health:

```
1. MySQL (healthy) ───┐
2. PostgreSQL (healthy) ┼──→ 4. Backend (depends on 1,2,3,5)
3. Redis (healthy) ────┘
5. Keycloak (depends on 2)
6. Frontend (depends on 4)
7. Prometheus (independent)
8. Grafana (depends on 7)
```

## Security

### Container Security

1. **Non-root users**
   - Backend runs as `appuser`
   - Minimal privileges

2. **Image security**
   - Official base images
   - Alpine variants (smaller attack surface)
   - Regular updates

3. **Network isolation**
   - Services on internal network
   - Only necessary ports exposed
   - No direct database access from outside

### Secret Management

**Development:**
- Plain text in `.env`
- Not committed to git

**Production:**
- Docker secrets
- Environment variables from vault
- No secrets in images

### Security Headers

Nginx adds security headers:
- `X-Frame-Options: SAMEORIGIN`
- `X-Content-Type-Options: nosniff`
- `X-XSS-Protection: 1; mode=block`
- `Referrer-Policy: no-referrer-when-downgrade`

## Scaling Considerations

### Horizontal Scaling

To scale services:
```bash
docker-compose up -d --scale backend=3
```

**Requirements:**
- Add load balancer (nginx)
- Session management (Redis)
- Shared storage for uploads

### Resource Allocation

**Development:**
- No limits
- Use host resources freely

**Production:**
- CPU limits per service
- Memory limits enforced
- Prevents resource exhaustion

## Troubleshooting Tools

### Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend

# Last 100 lines
docker-compose logs --tail=100 mysql
```

### Shell Access

```bash
# Backend
docker exec -it bsic-backend sh

# MySQL
docker exec -it bsic-mysql mysql -uroot -p

# Redis
docker exec -it bsic-redis redis-cli
```

### Network Debugging

```bash
# List networks
docker network ls

# Inspect network
docker network inspect bsic-network

# Test connectivity
docker exec bsic-backend ping mysql
```

### Resource Usage

```bash
# Container stats
docker stats

# Disk usage
docker system df

# Volume inspection
docker volume ls
docker volume inspect mysql-data
```

## Maintenance

### Updates

1. **Pull latest images:**
```bash
docker-compose pull
```

2. **Rebuild custom images:**
```bash
./docker-rebuild.sh prod
```

3. **Backup before major updates:**
```bash
./docker-backup.sh
```

### Cleanup

```bash
# Remove stopped containers
docker container prune

# Remove unused images
docker image prune -a

# Remove unused volumes (CAREFUL!)
docker volume prune

# Complete cleanup
docker system prune -a --volumes
```

## Performance Optimization

### Build Optimization

1. **Layer caching:**
   - Dependencies before source code
   - Maximize cache hits

2. **Multi-stage builds:**
   - Separate build and runtime
   - Smaller final images

3. **.dockerignore:**
   - Exclude unnecessary files
   - Faster build context

### Runtime Optimization

1. **JVM tuning:**
   - Appropriate heap sizes
   - G1GC for large heaps

2. **Database tuning:**
   - Connection pooling
   - Query optimization

3. **Caching:**
   - Redis for frequently accessed data
   - CDN for static assets

## Monitoring

### Metrics Collected

**Application:**
- Request rate
- Response times
- Error rates
- JVM metrics

**Infrastructure:**
- CPU usage
- Memory usage
- Disk I/O
- Network traffic

### Alerts (Configure in Prometheus)

- High error rate
- Slow response times
- Low disk space
- Service down

## Best Practices

1. **Always use docker-compose files**
   - Don't run containers manually
   - Maintain consistency

2. **Version everything**
   - Tag images with versions
   - Track compose file changes

3. **Regular backups**
   - Automate with cron
   - Test restore procedure

4. **Monitor logs**
   - Centralize logging
   - Set up alerts

5. **Update regularly**
   - Security patches
   - Dependency updates

6. **Test in development**
   - Mirror production setup
   - Validate changes

## Migration Path

### From Local Installation

1. Export existing data
2. Configure `.env`
3. Start Docker services
4. Import data
5. Verify functionality
6. Decommission local services

### To Production

1. Review security settings
2. Generate SSL certificates
3. Configure production `.env`
4. Test backup/restore
5. Deploy with `docker-compose.prod.yml`
6. Monitor and adjust

---

**Document Version**: 1.0
**Last Updated**: January 2024
**Maintained By**: BSIC DevOps Team
