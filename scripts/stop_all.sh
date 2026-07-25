#!/bin/bash

###############################################################################
# Stop All Docker Services Script
###############################################################################

echo "========================================================================"
echo "         Stopping All Atlas AI Docker Services"
echo "========================================================================"
echo ""

# Stop development environment
echo "Stopping development environment..."
docker compose -f docker-compose.dev.yml down 2>/dev/null || true

# Stop production environment
echo "Stopping production environment..."
docker compose down 2>/dev/null || true

echo ""
echo "✓ All services stopped"
echo ""
echo "To remove volumes and data (CAREFUL!):"
echo "  docker compose down -v"
echo "  docker compose -f docker-compose.dev.yml down -v"
