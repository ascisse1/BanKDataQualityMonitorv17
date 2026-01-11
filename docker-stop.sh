#!/bin/bash

# =====================================================
# BSIC Data Quality Platform - Stop Script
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
echo "  Stopping Docker Services"
echo "=========================================="
echo -e "${NC}"

# Check for --volumes flag
REMOVE_VOLUMES=false
if [ "$1" = "--volumes" ] || [ "$1" = "-v" ]; then
    REMOVE_VOLUMES=true
    echo -e "${RED}WARNING: This will remove all data volumes!${NC}"
    read -p "Are you sure? (yes/no): " -n 3 -r
    echo
    if [[ ! $REPLY =~ ^yes$ ]]; then
        echo -e "${YELLOW}Operation cancelled${NC}"
        exit 0
    fi
fi

# Stop services
echo -e "${YELLOW}Stopping services...${NC}"
docker-compose down

if [ "$REMOVE_VOLUMES" = true ]; then
    echo -e "${YELLOW}Removing volumes...${NC}"
    docker-compose down -v
    echo -e "${RED}All data has been removed${NC}"
fi

echo ""
echo -e "${GREEN}Services stopped successfully${NC}"
echo ""
echo -e "${BLUE}To start services again:${NC}"
echo -e "  ${YELLOW}./docker-start.sh [dev|prod]${NC}"
echo ""
