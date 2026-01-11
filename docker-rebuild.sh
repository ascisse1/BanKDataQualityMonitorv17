#!/bin/bash

# =====================================================
# BSIC Data Quality Platform - Rebuild Script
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
echo "  Rebuilding Docker Services"
echo "=========================================="
echo -e "${NC}"

# Determine environment (default: dev)
ENV=${1:-dev}

if [ "$ENV" != "dev" ] && [ "$ENV" != "prod" ]; then
    echo -e "${RED}Error: Invalid environment. Use 'dev' or 'prod'${NC}"
    echo "Usage: ./docker-rebuild.sh [dev|prod]"
    exit 1
fi

echo -e "${BLUE}Rebuilding in ${ENV} mode...${NC}"

# Stop services
echo -e "${YELLOW}Stopping services...${NC}"
docker-compose down

# Remove old images
echo -e "${YELLOW}Removing old images...${NC}"
docker-compose rm -f

# Rebuild with no cache
echo -e "${YELLOW}Rebuilding images (this may take several minutes)...${NC}"
if [ "$ENV" = "dev" ]; then
    docker-compose -f docker-compose.yml -f docker-compose.dev.yml build --no-cache
else
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml build --no-cache
fi

# Start services
echo -e "${YELLOW}Starting services...${NC}"
if [ "$ENV" = "dev" ]; then
    docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d
else
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
fi

# Wait for services
echo -e "${YELLOW}Waiting for services to be ready...${NC}"
sleep 10

# Check status
echo ""
echo -e "${GREEN}Service Status:${NC}"
docker-compose ps

echo ""
echo -e "${GREEN}Rebuild completed successfully!${NC}"
echo ""
