# Atlas AI - Docker Multi-Container Setup

## Table of Contents
- [Architecture Overview](#architecture-overview)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Development vs Production](#development-vs-production)
- [Services Overview](#services-overview)
- [Docker Compose Files](#docker-compose-files)
- [Environment Variables](#environment-variables)
- [Common Commands](#common-commands)
- [CI/CD Pipeline](#cicd-pipeline)
- [Troubleshooting](#troubleshooting)

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Nginx Reverse Proxy                         │
│                         (Port 80/443)                               │
│                                                                     │
│  ┌─────────────────┐                    ┌──────────────────────┐  │
│  │   /api/*         │                    │  /* (static files)    │  │
│  │   → Backend      │                    │  → Frontend           │  │
│  └─────────────────┘                    └──────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┼───────────────┐
              ▼               ▼               ▼
       ┌──────────┐   ┌──────────┐   ┌──────────┐
       │ Frontend │   │ Backend  │   │ Database │
       │ (Nginx)  │   │ (Flask)  │   │(Postgres)│
       │ Port 80  │   │ Port 8000│   │ Port 5432│
       └──────────┘   └──────────┘   └──────────┘
              │               │               │
              │          ┌────┴────┐          │
              │          │         │          │
              ▼          ▼         ▼          ▼
        ┌──────────────────────────────────────────┐
        │         Atlas AI Application             │
        │  • Chat Interface                        │
        │  • Rule-based & AI Responses             │
        │  • UK Immigration Guidance               │
        └──────────────────────────────────────────┘
```

### Production Architecture

```
                    ┌──────────────────┐
                    │   Internet       │
                    └────────┬─────────┘
                             │
                             ▼
                    ┌──────────────────┐
                    │  Nginx Proxy     │
                    │  (Port 80/443)   │
                    └────────┬─────────┘
                             │
              ┌──────────────┼──────────────┐
              ▼              ▼              ▼
       ┌──────────┐   ┌──────────┐   ┌──────────┐
       │ Frontend │   │ Backend  │   │Database  │
       │ Container│   │ Container│   │ Container│
       └──────────┘   └──────────┘   └──────────┘
              │              │               │
              │              │               │
              ▼              ▼               ▼
        Static HTML      Flask API      PostgreSQL
        CSS, JavaScript   Gunicorn        Data Store
```

---

## Prerequisites

### Required Software
- **Docker Engine**: 20.10+
- **Docker Compose**: 2.0+
- **Git**: 2.30+
- **Make**: 4.0+ (optional, for using Makefile)

### System Requirements
- **RAM**: Minimum 4GB (8GB recommended)
- **Disk**: Minimum 20GB free space
- **CPU**: 2+ cores recommended

### Install Docker
```bash
# Run the installation script
sudo bash docker_install.sh

# Verify installation
docker --version
docker compose version
```

---

## Quick Start

### Option 1: Using Make (Recommended)

```bash
# Install Docker (if not already installed)
make install

# Start development environment
make dev

# View logs
make logs-dev

# Stop development environment
make dev-down
```

### Option 2: Using Docker Compose Directly

```bash
# Development environment
docker compose -f docker-compose.dev.yml up -d

# Production environment
docker compose up -d

# Stop services
docker compose down
```

### Option 3: Using Scripts

```bash
# Development
./scripts/start_dev.sh

# Production
./scripts/start_prod.sh

# Stop
./scripts/stop_all.sh
```

---

## Development vs Production

### Development Environment
- **Hot reload**: Code changes reflect immediately
- **SQLite database**: No PostgreSQL needed (optional)
- **Debug mode**: Detailed error messages
- **Direct port access**: Backend on port 8000, Frontend on port 3000
- **Volume mounts**: Live code updates without rebuilding

```bash
make dev
# or
docker compose -f docker-compose.dev.yml up -d
```

**Access URLs:**
- Frontend: http://localhost:80
- Backend API: http://localhost:8000
- Database: localhost:5432 (if PostgreSQL enabled)

### Production Environment
- **Optimized builds**: Multi-stage builds, minimal image size
- **PostgreSQL**: Full database with persistence
- **Gunicorn**: Production WSGI server with multiple workers
- **Nginx reverse proxy**: Single entry point, load balancing ready
- **No debug mode**: Security and performance optimized

```bash
make prod
# or
docker compose up -d
```

**Access URLs:**
- Application: http://localhost
- SonarQube: http://localhost:9000
- Jenkins: http://localhost:8080

---

## Services Overview

### 1. Frontend (Nginx)
- **Purpose**: Serves static HTML/CSS/JavaScript files
- **Port**: 80 (internal), 3000 (dev)
- **Image**: Custom Nginx Alpine
- **Features**: 
  - Gzip compression
  - Security headers
  - Static asset caching
  - SPA (Single Page Application) support

### 2. Backend (Flask + Gunicorn)
- **Purpose**: Python Flask API for chat functionality
- **Port**: 8000 (internal)
- **Image**: Python 3.11 Slim with Gunicorn
- **Features**:
  - RESTful API endpoints
  - Session management
  - LLM integration (Ollama/Groq)
  - Rule-based dialogue management
  - RAG (Retrieval-Augmented Generation)

### 3. Database (PostgreSQL)
- **Purpose**: Persistent data storage
- **Port**: 5432 (internal), 5432 (dev)
- **Image**: PostgreSQL 15 Alpine
- **Features**:
  - Chat sessions storage
  - Message history
  - Audit logs
  - User feedback
  - Initialization scripts

### 4. Nginx Reverse Proxy
- **Purpose**: Single entry point, routes traffic
- **Port**: 80/443 (external)
- **Image**: Custom Nginx Alpine
- **Features**:
  - Rate limiting
  - Load balancing
  - SSL/TLS termination (ready for HTTPS)
  - Request routing
  - Security headers

### 5. SonarQube
- **Purpose**: Code quality analysis
- **Port**: 9000
- **Image**: SonarQube 9.9 Community
- **Features**:
  - Static code analysis
  - Bug detection
  - Vulnerability scanning
  - Code coverage reporting

### 6. Jenkins
- **Purpose**: CI/CD automation
- **Port**: 8080, 50000
- **Image**: Jenkins LTS with JDK 17
- **Features**:
  - Multibranch pipelines
  - Automated testing
  - Docker image building
  - Deployment automation

---

## Docker Compose Files

### Production: `docker-compose.yml`
- All services running in production mode
- PostgreSQL with persistent volumes
- Gunicorn for Flask (4 workers)
- Nginx reverse proxy as entry point
- SonarQube and Jenkins included

### Development: `docker-compose.dev.yml`
- Flask with debug mode and hot reload
- SQLite database (PostgreSQL optional)
- Direct port access for debugging
- Volume mounts for live code updates
- Relaxed caching for development

---

## Environment Variables

### Required Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `POSTGRES_USER` | PostgreSQL username | `atlas_user` | Yes |
| `POSTGRES_PASSWORD` | PostgreSQL password | `atlas_secure_pass_2024` | Yes |
| `POSTGRES_DB` | PostgreSQL database name | `atlas_ai_db` | Yes |
| `FLASK_SECRET_KEY` | Flask secret key for sessions | `atlas-ai-production-secret-2024-change-in-production` | Yes |

### Optional Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `FLASK_ENV` | Flask environment | `production` |
| `LOG_LEVEL` | Logging level | `INFO` |
| `WORKERS` | Number of Gunicorn workers | `4` |

### Setting Environment Variables

**Option 1: Using .env file**
```bash
# Copy example file
cp .env.example .env

# Edit with your values
nano .env
```

**Option 2: Export in shell**
```bash
export POSTGRES_USER=atlas_user
export POSTGRES_PASSWORD=your_password
export FLASK_SECRET_KEY=your_secret_key
```

---

## Common Commands

### Using Make (Easiest)

```bash
# Show all available commands
make help

# Development
make dev              # Start development environment
make dev-down         # Stop development environment
make dev-logs         # View development logs

# Production
make prod             # Start production environment
make prod-down        # Stop production environment
make prod-logs        # View production logs

# Database
make db-shell         # Open PostgreSQL shell
make db-backup        # Backup database
make db-restore       # Restore database

# Testing
make test             # Run tests locally
make test-docker      # Run tests in Docker

# Building
make build            # Build all images
make build-no-cache   # Build without cache

# Cleanup
make clean            # Remove containers and volumes
make clean-all        # Remove everything

# Utilities
make status           # Show service status
make logs             # View production logs
make shell-backend    # Open shell in backend container
make restart          # Restart all services
```

### Using Docker Compose Directly

```bash
# Development
docker compose -f docker-compose.dev.yml up -d
docker compose -f docker-compose.dev.yml down
docker compose -f docker-compose.dev.yml logs -f

# Production
docker compose up -d
docker compose down
docker compose logs -f
docker compose ps

# Database
docker exec -it atlas-database psql -U atlas_user -d atlas_ai_db

# Backend shell
docker exec -it atlas-backend /bin/bash

# Restart specific service
docker compose restart backend
```

---

## CI/CD Pipeline

### Jenkins Multibranch Pipeline

The project includes a multibranch pipeline that automatically:
1. Detects branches with `Jenkinsfile`
2. Runs SonarQube analysis
3. Builds Docker images
4. Pushes to Docker Hub
5. Deploys to appropriate environment

### Pipeline Workflow

```
Git Push → Jenkins Trigger → Checkout → SonarQube → Build → Push → Deploy
```

### Branch Strategy

| Branch | Environment | Auto-Deploy |
|--------|-------------|-------------|
| `main` | Production | Yes |
| `develop` | Staging | Yes |
| `feature/*` | Development | No |
| `devops-setup` | DevOps | No |

### Required Jenkins Credentials

1. **github-credentials**: GitHub username/password or SSH key
2. **docker-hub-credentials**: Docker Hub username/password
3. **sonarqube-token**: SonarQube authentication token

### Setup Jenkins

```bash
# Run setup script
make jenkins-setup
# or
bash scripts/setup_jenkins_job.sh
```

Then configure in Jenkins UI:
1. Go to http://localhost:8080
2. Get initial admin password: `docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword`
3. Install suggested plugins
4. Add credentials
5. Create multibranch pipeline job

---

## Project Structure

```
Atlas-AI-Project/
├── docker/                          # Docker configurations
│   ├── backend/                     # Backend Dockerfiles
│   │   ├── Dockerfile               # Production
│   │   └── Dockerfile.dev           # Development
│   ├── frontend/                    # Frontend Dockerfiles
│   │   ├── Dockerfile               # Production
│   │   ├── Dockerfile.dev           # Development
│   │   ├── nginx.conf               # Production Nginx config
│   │   └── nginx.dev.conf           # Development Nginx config
│   ├── nginx-proxy/                 # Reverse proxy
│   │   ├── Dockerfile               # Production
│   │   ├── Dockerfile.dev           # Development
│   │   ├── nginx.conf               # Production config
│   │   └── nginx.dev.conf           # Development config
│   └── database/                    # Database
│       └── init.sql                 # PostgreSQL initialization
├── scripts/                         # Utility scripts
│   ├── setup_jenkins_job.sh         # Jenkins setup
│   └── update_requirements.sh       # Update dependencies
├── src/                             # Source code
│   ├── api/                         # Flask API
│   ├── database/                    # Database models
│   ├── core/                        # Core modules
│   ├── dialogue/                    # Dialogue management
│   └── ...
├── frontend/                        # Frontend files
│   ├── templates/                   # HTML templates
│   └── static/                      # CSS, JS, images
├── data/                            # Data files
├── tests/                           # Test files
├── docker-compose.yml               # Production compose
├── docker-compose.dev.yml           # Development compose
├── Dockerfile                       # Legacy (root-level)
├── docker_install.sh                # Docker installation script
├── .env.example                     # Environment variables template
├── .dockerignore                    # Docker ignore file
├── Makefile                         # Command shortcuts
├── Jenkinsfile                      # CI/CD pipeline
└── README_DOCKER.md                 # This file
```

---

## Troubleshooting

### Docker Compose Issues

```bash
# Check service status
docker compose ps

# View logs for specific service
docker compose logs backend
docker compose logs frontend
docker compose logs database

# Restart a service
docker compose restart backend

# Rebuild a service
docker compose build backend
docker compose up -d backend
```

### Database Connection Issues

```bash
# Check if database is running
docker compose ps database

# Check database logs
docker compose logs database

# Connect to database
make db-shell
# or
docker exec -it atlas-database psql -U atlas_user -d atlas_ai_db

# Check database health
docker compose exec database pg_isready -U atlas_user -d atlas_ai_db
```

### Port Conflicts

If ports 80, 8000, or 5432 are already in use:

```bash
# Find what's using the port
sudo lsof -i :80
sudo lsof -i :8000

# Stop conflicting service
sudo systemctl stop apache2  # If Apache is using port 80

# Or change ports in docker-compose.yml
```

### Permission Issues

```bash
# Fix Docker socket permissions
sudo usermod -aG docker $USER
newgrp docker

# Fix volume permissions
sudo chown -R 1000:1000 ./data/sessions
sudo chown -R 1000:1000 ./logs
```

### Out of Disk Space

```bash
# Check Docker disk usage
docker system df

# Clean up
make clean
# or
docker system prune -a -f

# Remove unused volumes (CAREFUL!)
docker volume prune -f
```

### Container Keeps Restarting

```bash
# Check container logs
docker compose logs backend

# Common causes:
# 1. Port already in use
# 2. Database not ready
# 3. Missing environment variables
# 4. Application error on startup

# Check container status
docker compose ps
```

---

## Security Considerations

### Production Deployment

1. **Change default passwords**: Update `POSTGRES_PASSWORD` and `FLASK_SECRET_KEY`
2. **Use secrets management**: Consider Docker Secrets or vault
3. **Enable HTTPS**: Add SSL certificates to `docker/nginx-proxy/ssl/`
4. **Firewall**: Only expose ports 80 and 443
5. **Regular updates**: Keep Docker images updated
6. **Scan images**: Use `docker scan` for vulnerabilities

### Environment Variables

- Never commit `.env` to version control
- Use strong, unique passwords
- Rotate secrets regularly
- Use different credentials for dev/staging/production

---

## Performance Optimization

### Production Optimizations

1. **Multi-stage builds**: Reduce image size
2. **Gunicorn workers**: `2 * CPU cores + 1`
3. **Database indexing**: Already configured in `init.sql`
4. **Nginx caching**: Static assets cached for 1 year
5. **Gzip compression**: Enabled in Nginx
6. **Connection pooling**: SQLAlchemy pool configured

### Monitoring

```bash
# Check resource usage
docker stats

# View logs
make logs

# Database performance
make db-shell
# Then in PostgreSQL:
# \dt (list tables)
# SELECT * FROM session_summary;
```

---

## Next Steps

1. **Configure environment**: Copy `.env.example` to `.env` and update values
2. **Start development**: Run `make dev`
3. **Access application**: Open http://localhost
4. **Run tests**: Run `make test`
5. **Setup CI/CD**: Configure Jenkins and SonarQube
6. **Deploy to production**: Use `make prod`

---

## Support

For issues and questions:
1. Check this README
2. Review `ASSIGNMENT_SUBMISSION.md` for detailed explanations
3. Check container logs: `make logs`
4. Verify Docker installation: `docker --version`

---

## License

See [LICENSE](LICENSE) file for details.

---

**Built with ❤️ for Atlas AI - UK Immigration Guidance Assistant**
