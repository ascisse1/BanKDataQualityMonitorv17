#!/bin/bash

# =====================================================
# BSIC Data Quality Platform - Backup Script
# =====================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "=========================================="
echo "  BSIC Data Quality Platform"
echo "  Backup Script"
echo "=========================================="
echo -e "${NC}"

# Create backup directory with timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="./backups/${TIMESTAMP}"
mkdir -p "${BACKUP_DIR}"

echo -e "${YELLOW}Creating backup in ${BACKUP_DIR}...${NC}"

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo -e "${RED}Error: .env file not found${NC}"
    exit 1
fi

# Backup MySQL
echo -e "${YELLOW}Backing up MySQL database...${NC}"
docker exec bsic-mysql mysqldump \
    -u${DB_USER} \
    -p${DB_PASSWORD} \
    ${DB_NAME} \
    > "${BACKUP_DIR}/mysql_backup.sql"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}MySQL backup completed${NC}"
else
    echo -e "${RED}MySQL backup failed${NC}"
    exit 1
fi

# Backup PostgreSQL (Keycloak)
echo -e "${YELLOW}Backing up PostgreSQL database (Keycloak)...${NC}"
docker exec bsic-postgres-keycloak pg_dump \
    -U ${KEYCLOAK_DB_USER} \
    ${KEYCLOAK_DB_NAME} \
    > "${BACKUP_DIR}/postgres_keycloak_backup.sql"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}PostgreSQL backup completed${NC}"
else
    echo -e "${RED}PostgreSQL backup failed${NC}"
    exit 1
fi

# Backup Redis (if needed)
echo -e "${YELLOW}Backing up Redis data...${NC}"
docker exec bsic-redis redis-cli --rdb /tmp/dump.rdb save
docker cp bsic-redis:/data/dump.rdb "${BACKUP_DIR}/redis_backup.rdb" 2>/dev/null || echo -e "${YELLOW}Redis backup skipped (no data)${NC}"

# Backup configuration files
echo -e "${YELLOW}Backing up configuration files...${NC}"
cp .env "${BACKUP_DIR}/.env.backup"
cp docker-compose.yml "${BACKUP_DIR}/docker-compose.yml.backup"

# Create backup info file
cat > "${BACKUP_DIR}/backup_info.txt" <<EOF
BSIC Data Quality Platform Backup
==================================
Backup Date: $(date)
Timestamp: ${TIMESTAMP}

Contents:
- MySQL database (${DB_NAME})
- PostgreSQL database (${KEYCLOAK_DB_NAME})
- Redis data
- Configuration files

To restore this backup:
1. Stop all services: ./docker-stop.sh
2. Copy backup files to restore location
3. Start services: ./docker-start.sh
4. Restore MySQL: cat mysql_backup.sql | docker exec -i bsic-mysql mysql -u${DB_USER} -p${DB_PASSWORD} ${DB_NAME}
5. Restore PostgreSQL: cat postgres_keycloak_backup.sql | docker exec -i bsic-postgres-keycloak psql -U ${KEYCLOAK_DB_USER} ${KEYCLOAK_DB_NAME}
EOF

# Compress backup
echo -e "${YELLOW}Compressing backup...${NC}"
cd backups
tar -czf "${TIMESTAMP}.tar.gz" "${TIMESTAMP}"
rm -rf "${TIMESTAMP}"
cd ..

BACKUP_SIZE=$(du -h "backups/${TIMESTAMP}.tar.gz" | cut -f1)

echo ""
echo -e "${GREEN}=========================================="
echo "  Backup Completed Successfully!"
echo "==========================================${NC}"
echo ""
echo -e "${BLUE}Backup Information:${NC}"
echo -e "  Location: ${GREEN}backups/${TIMESTAMP}.tar.gz${NC}"
echo -e "  Size:     ${GREEN}${BACKUP_SIZE}${NC}"
echo ""
echo -e "${BLUE}To restore this backup:${NC}"
echo -e "  1. Extract: ${YELLOW}tar -xzf backups/${TIMESTAMP}.tar.gz -C backups/${NC}"
echo -e "  2. Follow instructions in ${YELLOW}backups/${TIMESTAMP}/backup_info.txt${NC}"
echo ""
