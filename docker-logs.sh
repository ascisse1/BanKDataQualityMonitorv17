#!/bin/bash

# =====================================================
# BSIC Data Quality Platform - Logs Viewer Script
# =====================================================

# Colors for output
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}"
echo "=========================================="
echo "  BSIC Data Quality Platform"
echo "  Docker Logs Viewer"
echo "=========================================="
echo -e "${NC}"

SERVICE=$1

if [ -z "$SERVICE" ]; then
    echo -e "${YELLOW}Available services:${NC}"
    docker-compose ps --services
    echo ""
    echo -e "${YELLOW}Usage: ./docker-logs.sh [service-name]${NC}"
    echo -e "Example: ./docker-logs.sh backend"
    echo ""
    echo -e "${YELLOW}To view all logs:${NC}"
    docker-compose logs -f --tail=100
else
    echo -e "${YELLOW}Showing logs for: ${SERVICE}${NC}"
    echo ""
    docker-compose logs -f --tail=100 "$SERVICE"
fi
