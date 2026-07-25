# DevOps Assignment Submission

## 📋 Assignment Overview
This repository contains a complete DevOps CI/CD pipeline setup with Docker, Jenkins, and SonarQube integration.

## 📁 Files Submitted

### 1. `docker_install.sh`
**Purpose**: Automated Docker Engine installation script for Ubuntu/Debian Linux

**Features**:
- Installs Docker Engine, CLI, and Docker Compose
- Adds Docker's official GPG key for secure package verification
- Configures Docker repository
- Verifies installation with test container
- Sets up docker group for non-root access

**Usage**:
```bash
sudo bash docker_install.sh
```

**What it does**:
1. Checks for root privileges
2. Detects OS version (Ubuntu/Debian only)
3. Updates package index
4. Installs prerequisites (curl, gnupg, ca-certificates)
5. Adds Docker GPG key
6. Adds Docker repository
7. Installs Docker Engine
8. Verifies installation
9. Sets up docker group

---

### 2. `docker-compose.yml`
**Purpose**: Multi-container Docker setup for Jenkins and SonarQube

**Services**:
1. **sonarqube-db**: PostgreSQL database for SonarQube
2. **sonarqube**: SonarQube code quality analysis server
3. **jenkins**: Jenkins CI/CD automation server

**Volumes** (Persistent Storage):
- `sonarqube-db-data`: Database files
- `sonarqube-data`: SonarQube configuration and data
- `sonarqube-logs`: Application logs
- `sonarqube-extensions`: Plugins
- `jenkins-home`: Jenkins configuration and jobs

**Networks**:
- `sonarqube-network`: Bridge network for container communication

**Usage**:
```bash
# Start all services
docker compose up -d

# Check status
docker compose ps

# View logs
docker compose logs -f

# Stop services
docker compose down
```

**Access URLs**:
- SonarQube: http://localhost:9000
- Jenkins: http://localhost:8080

---

### 3. `Jenkinsfile`
**Purpose**: Declarative Jenkins Pipeline for CI/CD automation

**Pipeline Stages**:

#### Stage 1: Checkout Code
- Checks out code from GitHub repository
- Displays commit information
- Prepares workspace

#### Stage 2: SonarQube Analysis
- Installs SonarQube Scanner
- Scans code for bugs, vulnerabilities, and code smells
- Generates quality report
- Viewable at: http://localhost:9000

#### Stage 3: Build Docker Image
- Logs in to Docker Hub
- Builds Docker image with version tag
- Pushes image to Docker Hub

**Pipeline Features**:
- Automatic triggers on GitHub push
- Timeout protection (1 hour max)
- Concurrent build prevention
- Build history retention (last 10 builds)
- Success/failure notifications

---

## 🚀 How to Use This Setup

### Prerequisites
- Ubuntu/Debian Linux system
- Minimum 4GB RAM (8GB recommended)
- 20GB free disk space

### Step 1: Install Docker
```bash
sudo bash docker_install.sh
```

### Step 2: Start Jenkins and SonarQube
```bash
docker compose up -d
```

### Step 3: Configure Jenkins
1. Access Jenkins at http://localhost:8080
2. Get initial admin password:
   ```bash
   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```
3. Install suggested plugins
4. Create admin user

### Step 4: Configure SonarQube
1. Access SonarQube at http://localhost:9000
2. Default credentials: admin/admin
3. Change password when prompted
4. Generate authentication token for Jenkins

### Step 5: Configure Jenkins Pipeline
1. In Jenkins, create a new Pipeline job
2. Point to this repository
3. Set Jenkinsfile path to `Jenkinsfile`
4. Add credentials:
   - GitHub credentials
   - SonarQube token
   - Docker Hub credentials
5. Run the pipeline

### Step 6: Test the Pipeline
1. Make a change in your code
2. Push to GitHub
3. Pipeline should trigger automatically
4. Check SonarQube for analysis results
5. Check Docker Hub for built image

---

## 📊 Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                         GitHub                              │
│                  (Code Repository)                          │
└───────────────────────┬─────────────────────────────────────┘
                        │
                        │ git push
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                      Jenkins                                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Pipeline: Checkout → SonarQube → Docker Build       │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                             │
│  • Checks out code from GitHub                             │
│  • Runs SonarQube analysis                                 │
│  • Builds Docker image                                     │
└───────────────┬─────────────────────────────┬───────────────┘
                │                             │
                │                             │
    ┌───────────▼──────────┐    ┌──────────────▼─────────────┐
    │    SonarQube         │    │     Docker Hub             │
    │  • Code analysis     │    │  • Image registry          │
    │  • Quality reports   │    │  • Stores built images     │
    │  • localhost:9000    │    │                            │
    └──────────────────────┘    └────────────────────────────┘
                ▲
                │
    ┌───────────┴──────────┐
    │   PostgreSQL          │
    │  • SonarQube DB       │
    │  • Stores analysis    │
    └──────────────────────┘
```

---

## 🔧 Configuration Details

### Environment Variables
- `DOCKER_IMAGE`: Docker image name
- `DOCKER_TAG`: Build number tag
- `SONARQUBE_URL`: SonarQube server URL
- `SONARQUBE_TOKEN`: Authentication token
- `GIT_REPO`: GitHub repository URL

### Credentials Required in Jenkins
1. `github-credentials`: GitHub username/password or SSH key
2. `sonarqube-token`: SonarQube authentication token
3. `docker-hub-credentials`: Docker Hub username/password

### Port Mapping
- **9000:9000** - SonarQube web interface
- **8080:8080** - Jenkins web interface
- **50000:50000** - Jenkins agent port

---

## 📚 Learning Resources

### Docker
- Official Docs: https://docs.docker.com
- Docker Compose: https://docs.docker.com/compose/

### Jenkins
- Official Docs: https://www.jenkins.io/doc/
- Pipeline Syntax: https://www.jenkins.io/doc/book/pipeline/syntax/

### SonarQube
- Official Docs: https://docs.sonarqube.org/

### Git
- Pro Git Book: https://git-scm.com/book/en/v2

---

## ✅ Assignment Checklist

- [x] GitHub Repository created (Atlas-AI-Project)
- [x] Sample project code committed
- [x] Branch created (devops-setup)
- [x] Docker installation script created (docker_install.sh)
- [x] Docker Compose file created (docker-compose.yml)
- [x] Jenkins pipeline created (Jenkinsfile)
- [ ] Files pushed to GitHub (pending authentication)

---

## 👨‍💻 Author
**Name**: Usama Shafiq  
**Email**: usamian.dev@gmail.com  
**GitHub**: https://github.com/usamian

---

## 📝 Notes
- All files are created on the `devops-setup` branch
- Main branch contains the original Atlas AI Project code
- This setup is for educational purposes
- Ensure to use strong passwords and secure credentials in production

