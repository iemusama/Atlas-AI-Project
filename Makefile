###############################################################################
# Atlas AI - Makefile for Docker Operations
# Simplifies common Docker commands
###############################################################################

.PHONY: help install dev prod stop clean logs test build push

# Default target
help: ## Show this help message
	@echo "Atlas AI - Docker Operations"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ============================================================================
# Installation
# ============================================================================

install: ## Install Docker using docker_install.sh
	@echo "Installing Docker..."
	sudo bash docker_install.sh

# ============================================================================
# Development
# ============================================================================

dev: ## Start development environment (hot reload enabled)
	@echo "Starting development environment..."
	docker compose -f docker-compose.dev.yml up -d
	@echo ""
	@echo "✓ Development environment started!"
	@echo "  Frontend: http://localhost:80"
	@echo "  Backend API: http://localhost:8000"
	@echo "  Database: localhost:5432"

dev-down: ## Stop development environment
	@echo "Stopping development environment..."
	docker compose -f docker-compose.dev.yml down

dev-logs: ## View development logs
	docker compose -f docker-compose.dev.yml logs -f

# ============================================================================
# Production
# ============================================================================

prod: ## Start production environment
	@echo "Starting production environment..."
	docker compose up -d
	@echo ""
	@echo "✓ Production environment started!"
	@echo "  Application: http://localhost"
	@echo "  SonarQube: http://localhost:9000"
	@echo "  Jenkins: http://localhost:8080"

prod-down: ## Stop production environment
	@echo "Stopping production environment..."
	docker compose down

prod-logs: ## View production logs
	docker compose logs -f

# ============================================================================
# Database
# ============================================================================

db-shell: ## Open PostgreSQL shell
	docker exec -it atlas-database psql -U atlas_user -d atlas_ai_db

db-backup: ## Backup PostgreSQL database
	@echo "Backing up database..."
	docker exec atlas-database pg_dump -U atlas_user atlas_ai_db > backup_$(shell date +%Y%m%d_%H%M%S).sql
	@echo "✓ Database backed up"

db-restore: ## Restore PostgreSQL database from backup
	@echo "Restoring database..."
	docker exec -i atlas-database psql -U atlas_user -d atlas_ai_db < backup.sql
	@echo "✓ Database restored"

# ============================================================================
# Testing
# ============================================================================

test: ## Run tests
	@echo "Running tests..."
	pytest tests/ -v --cov=src --cov-report=html

test-docker: ## Run tests in Docker
	@echo "Running tests in Docker..."
	docker compose exec backend pytest tests/ -v

# ============================================================================
# Building
# ============================================================================

build: ## Build all Docker images
	@echo "Building Docker images..."
	docker compose build

build-no-cache: ## Build Docker images without cache
	@echo "Building Docker images (no cache)..."
	docker compose build --no-cache

# ============================================================================
# Cleanup
# ============================================================================

clean: ## Remove all containers, volumes, and images
	@echo "Cleaning up Docker resources..."
	docker compose down -v
	docker system prune -f
	@echo "✓ Cleanup complete"

clean-all: ## Remove everything including images
	@echo "Removing all Docker resources..."
	docker compose down -v --rmi all
	docker system prune -a -f
	@echo "✓ Complete cleanup done"

# ============================================================================
# Logs
# ============================================================================

logs: ## View production logs
	docker compose logs -f

logs-dev: ## View development logs
	docker compose -f docker-compose.dev.yml logs -f

# ============================================================================
# Utilities
# ============================================================================

status: ## Show status of all services
	@echo "Production services:"
	@docker compose ps
	@echo ""
	@echo "Development services:"
	@docker compose -f docker-compose.dev.yml ps

shell-backend: ## Open shell in backend container
	docker exec -it atlas-backend /bin/bash

shell-db: ## Open shell in database container
	docker exec -it atlas-database bash

restart: ## Restart all production services
	docker compose restart

restart-dev: ## Restart all development services
	docker compose -f docker-compose.dev.yml restart

# ============================================================================
# CI/CD
# ============================================================================

jenkins-setup: ## Setup Jenkins multibranch pipeline
	@echo "Setting up Jenkins multibranch pipeline..."
	bash scripts/setup_jenkins_job.sh

sonarqube-setup: ## Setup SonarQube project
	@echo "Setting up SonarQube..."
	@echo "1. Go to http://localhost:9000"
	@echo "2. Login with admin/admin"
	@echo "3. Create new project: atlas-ai-project"
	@echo "4. Generate authentication token"
	@echo "5. Add token to Jenkins credentials as 'sonarqube-token'"
