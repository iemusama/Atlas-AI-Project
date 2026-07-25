#!/bin/bash

###############################################################################
# Start Development Environment Script
###############################################################################

set -e

echo "========================================================================"
echo "         Starting Atlas AI Development Environment"
echo "========================================================================"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker is not installed. Please run: sudo bash docker_install.sh"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker compose &> /dev/null; then
    echo "ERROR: Docker Compose is not installed."
    exit 1
fi

# Create necessary directories
echo "Creating necessary directories..."
mkdir -p data/sessions logs

# Start services
echo "Starting development services..."
docker compose -f docker-compose.dev.yml up -d

# Wait for services to be ready
echo ""
echo "Waiting for services to start..."
sleep 10

# Check service status
echo ""
echo "Checking service status..."
docker compose -f docker-compose.dev.yml ps

echo ""
echo "========================================================================"
echo "         Development Environment Started!"
echo "========================================================================"
echo ""
echo "Services running:"
echo "  • Frontend:  http://localhost:80"
echo "  • Backend:   http://localhost:8000"
echo "  • Database:  localhost:5432 (optional)"
echo ""
echo "Useful commands:"
echo "  • View logs:  docker compose -f docker-compose.dev.yml logs -f"
echo "  • Stop:       docker compose -f docker-compose.dev.yml down"
echo "  • Restart:    docker compose -f docker-compose.dev.yml restart"
echo ""
