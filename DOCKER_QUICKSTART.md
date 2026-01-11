# Docker Quick Start Guide

Get the BSIC Data Quality Platform running in 5 minutes!

## Prerequisites

- Docker and Docker Compose installed
- 8GB RAM minimum
- 20GB free disk space

## Installation Steps

### 1. Setup Environment

```bash
# Copy environment configuration
cp .env.example .env
```

### 2. Start All Services

```bash
# For development
./docker-start.sh dev

# For production
./docker-start.sh prod
```

That's it! The script will:
- Build all Docker images
- Start all services
- Initialize databases
- Configure authentication

### 3. Access the Platform

Wait 1-2 minutes for services to initialize, then access:

| Service | URL | Credentials |
|---------|-----|-------------|
| **Application** | http://localhost | admin / admin123 |
| **Keycloak Admin** | http://localhost:8180 | admin / admin |
| **Grafana** | http://localhost:3000 | admin / admin |

## Test Users

- **Admin**: `admin` / `admin123` - Full access
- **Auditor**: `auditor` / `auditor123` - Read-only access
- **Agency User**: `agency001` / `agency123` - Branch-specific access

## Common Commands

```bash
# View logs
./docker-logs.sh

# View specific service logs
./docker-logs.sh backend

# Stop all services
./docker-stop.sh

# Rebuild everything
./docker-rebuild.sh dev

# Backup data
./docker-backup.sh
```

## Verify Installation

1. Open http://localhost
2. Login with admin / admin123
3. You should see the dashboard

## Troubleshooting

### Services not starting?
```bash
# Check status
docker-compose ps

# View all logs
docker-compose logs
```

### Port conflicts?
Edit `.env` and change port numbers:
```env
FRONTEND_PORT=8000
BACKEND_PORT=8081
```

### Need to reset everything?
```bash
./docker-stop.sh --volumes
./docker-start.sh dev
```

## What's Running?

After successful start, you have:

- ✅ React Frontend (Nginx)
- ✅ Spring Boot Backend
- ✅ MySQL Database
- ✅ Keycloak Authentication
- ✅ PostgreSQL (Keycloak DB)
- ✅ Redis Cache
- ✅ Prometheus Monitoring
- ✅ Grafana Dashboards

## Next Steps

- Read the full documentation: [DOCKER_README.md](./DOCKER_README.md)
- Configure for production
- Set up SSL certificates
- Configure backups

## Need Help?

Check the detailed guide: [DOCKER_README.md](./DOCKER_README.md)

---

**Happy Dockerizing! 🐳**
