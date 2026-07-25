#!/bin/bash

###############################################################################
# Start Production Environment Script
###############################################################################

set -e

echo "========================================================================"
echo "         Starting Atlas AI Production Environment"
echo "========================================================================"
echo ""

# Check if .env file exists
if [ ! -f .env ]; then
    echo "WARNING: .env file not found!"
    echo "Copying from .env.example..."
    cp .env.example .env
    echo ""
    echo "IMPORTANT: Please edit .env file with your configuration:"
    echo "  nano .env"
    echo ""
    read -p "Press Enter after updating .env file..."
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker is not installed. Please run: sudo bash docker_install.sh"
    exit 1
fi

# Create necessary directories
echo "Creating necessary directories..."
mkdir -p data/sessions logs

# Start services
echo "Starting production services..."
docker compose up -d

# Wait for services to be ready
echo ""
echo "Waiting for services to start (this may take 2-3 minutes)..."
sleep 30

# Check service status
echo ""
echo "Checking service status..."
docker compose ps

echo ""
echo "========================================================================"
echo "         Production Environment Started!"
echo "========================================================================"
echo ""
echo "Services running:"
echo "  • Application: http://localhost"
echo "  • SonarQube:   http://localhost:9000 (admin/admin)"
echo "  • Jenkins:     http://localhost:8080"
echo ""
echo "Useful commands:"
echo "  • View logs:  docker compose logs -f"
echo "  • Stop:       docker compose down"
echo "  • Restart:    docker compose restart"
echo ""
