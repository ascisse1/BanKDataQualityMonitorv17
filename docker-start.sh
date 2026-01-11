#!/bin/bash

# =====================================================
# BSIC Data Quality Platform - Start Script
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
echo "  Starting Docker Services"
echo "=========================================="
echo -e "${NC}"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed${NC}"
    echo "Please install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Error: Docker Compose is not installed${NC}"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

# Check if .env file exists, if not create it from .env.example
if [ ! -f .env ]; then
    echo -e "${YELLOW}No .env file found. Creating from .env.example...${NC}"
    if [ -f .env.example ]; then
        cp .env.example .env
        echo -e "${GREEN}.env file created successfully${NC}"
        echo -e "${YELLOW}Please review and update .env file with your configuration${NC}"
    else
        echo -e "${RED}Error: .env.example not found${NC}"
        exit 1
    fi
fi

# Determine environment (default: dev)
ENV=${1:-dev}

if [ "$ENV" != "dev" ] && [ "$ENV" != "prod" ]; then
    echo -e "${RED}Error: Invalid environment. Use 'dev' or 'prod'${NC}"
    echo "Usage: ./docker-start.sh [dev|prod]"
    exit 1
fi

echo -e "${BLUE}Starting in ${ENV} mode...${NC}"

# Build and start services
if [ "$ENV" = "dev" ]; then
    echo -e "${YELLOW}Starting development environment...${NC}"
    docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
else
    echo -e "${YELLOW}Starting production environment...${NC}"
    docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
fi

# Wait for services to be healthy
echo -e "${YELLOW}Waiting for services to be ready...${NC}"
sleep 10

# Check service status
echo ""
echo -e "${GREEN}Service Status:${NC}"
docker-compose ps

echo ""
echo -e "${GREEN}=========================================="
echo "  Services Started Successfully!"
echo "==========================================${NC}"
echo ""
echo -e "${BLUE}Access URLs:${NC}"
echo -e "  Frontend:    ${GREEN}http://localhost${NC}"
echo -e "  Backend API: ${GREEN}http://localhost:8080${NC}"
echo -e "  Keycloak:    ${GREEN}http://localhost:8180${NC}"
echo -e "  Grafana:     ${GREEN}http://localhost:3000${NC}"
echo -e "  Prometheus:  ${GREEN}http://localhost:9090${NC}"
echo ""
echo -e "${BLUE}Default Credentials:${NC}"
echo -e "  Admin:       ${YELLOW}admin / admin123${NC}"
echo -e "  Auditor:     ${YELLOW}auditor / auditor123${NC}"
echo -e "  Agency User: ${YELLOW}agency001 / agency123${NC}"
echo -e "  Grafana:     ${YELLOW}admin / admin${NC}"
echo -e "  Keycloak:    ${YELLOW}admin / admin${NC}"
echo ""
echo -e "${BLUE}Useful Commands:${NC}"
echo -e "  View logs:        ${YELLOW}docker-compose logs -f [service-name]${NC}"
echo -e "  Stop services:    ${YELLOW}./docker-stop.sh${NC}"
echo -e "  Rebuild services: ${YELLOW}./docker-rebuild.sh${NC}"
echo -e "  Backup data:      ${YELLOW}./docker-backup.sh${NC}"
echo ""
