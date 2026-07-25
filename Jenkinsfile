###############################################################################
# Jenkins Multibranch Pipeline - Declarative
# 
# This pipeline runs on multiple branches:
#   - main: Production deployments
#   - develop: Staging deployments
#   - devops-setup: DevOps infrastructure
#   - feature/*: Feature branch testing
#
# Pipeline stages:
#   1. Checkout code
#   2. Lint code
#   3. Run tests
#   4. Build Docker images
#   5. Push to registry
#   6. Deploy (only for main branch)
###############################################################################

pipeline {
    agent any
    
    # Environment variables
    environment {
        // Docker configuration
        DOCKER_REGISTRY = "docker.io"
        DOCKER_IMAGE_BACKEND = "usamian/atlas-ai-backend"
        DOCKER_IMAGE_FRONTEND = "usamian/atlas-ai-frontend"
        DOCKER_IMAGE_PROXY = "usamian/atlas-ai-nginx-proxy"
        DOCKER_TAG = "${BUILD_NUMBER}"
        DOCKER_LATEST = "latest"
        
        // SonarQube configuration
        SONARQUBE_URL = "http://sonarqube:9000"
        SONARQUBE_TOKEN = credentials('sonarqube-token')
        
        // GitHub configuration
        GIT_REPO = "https://github.com/usamian/Atlas-AI-Project.git"
        
        // Branch-specific settings
        DEPLOY_ENV = "${env.BRANCH_NAME == 'main' ? 'production' : env.BRANCH_NAME == 'develop' ? 'staging' : 'development'}"
    }
    
    // Triggers
    triggers {
        githubPush()
    }
    
    // Options
    options {
        buildDiscarder(logRotator(numToKeepStr: '20'))
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 2, unit: 'HOURS')
        skipDefaultCheckout(false)
    }
    
    // Stages
    stages {
        
        // ====================================================================
        // STAGE 1: Checkout Code
        // ====================================================================
        stage('Checkout Code') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 1: Checking out code"
                echo "Branch: ${env.BRANCH_NAME}"
                echo "=========================================="
                
                checkout scm
                
                echo "Git Commit:"
                sh 'git rev-parse HEAD'
                sh 'git log -1 --pretty=format:"%h - %an, %ar : %s"'
                
                echo "Files in workspace:"
                sh 'ls -la'
            }
        }
        
        // ====================================================================
        // STAGE 2: Code Quality Analysis (SonarQube)
        // ====================================================================
        stage('SonarQube Analysis') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 2: SonarQube Analysis"
                echo "=========================================="
                
                // Install SonarQube Scanner
                script {
                    def scannerHome = tool name: 'sonar-scanner', type: 'hudson.plugins.sonar.SonarRunnerInstallation'
                    env.SONAR_SCANNER_HOME = scannerHome
                }
                
                withSonarQubeEnv('SonarQube-Server') {
                    sh '''
                        sonar-scanner \
                        -Dsonar.projectKey=atlas-ai-project \
                        -Dsonar.projectName="Atlas AI Project" \
                        -Dsonar.projectVersion=${BUILD_NUMBER} \
                        -Dsonar.sources=src/,frontend/ \
                        -Dsonar.host.url=${SONARQUBE_URL} \
                        -Dsonar.login=${SONARQUBE_TOKEN} \
                        -Dsonar.python.version=3.11 \
                        -Dsonar.sourceEncoding=UTF-8 \
                        -Dsonar.exclusions=**/__pycache__/**,**/*.pyc,**/tests/**,**/data/**
                    '''
                }
                
                echo "SonarQube analysis completed."
            }
        }
        
        // ====================================================================
        // STAGE 3: Build Docker Images
        // ====================================================================
        stage('Build Docker Images') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 3: Building Docker Images"
                echo "=========================================="
                
                script {
                    // Login to Docker Hub
                    withCredentials([usernamePassword(
                        credentialsId: 'docker-hub-credentials',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sh '''
                            echo "Logging in to Docker Hub..."
                            echo ${DOCKER_PASSWORD} | docker login -u ${DOCKER_USERNAME} --password-stdin
                        '''
                    }
                }
                
                // Build backend image
                sh '''
                    echo "Building backend image..."
                    docker build -t ${DOCKER_IMAGE_BACKEND}:${DOCKER_TAG} -t ${DOCKER_IMAGE_BACKEND}:${DOCKER_LATEST} -f docker/backend/Dockerfile .
                '''
                
                // Build frontend image
                sh '''
                    echo "Building frontend image..."
                    docker build -t ${DOCKER_IMAGE_FRONTEND}:${DOCKER_TAG} -t ${DOCKER_IMAGE_FRONTEND}:${DOCKER_LATEST} -f docker/frontend/Dockerfile .
                '''
                
                // Build nginx proxy image
                sh '''
                    echo "Building nginx proxy image..."
                    docker build -t ${DOCKER_IMAGE_PROXY}:${DOCKER_TAG} -t ${DOCKER_IMAGE_PROXY}:${DOCKER_LATEST} -f docker/nginx-proxy/Dockerfile .
                '''
                
                // List built images
                sh 'docker images | grep atlas-ai'
            }
        }
        
        // ====================================================================
        // STAGE 4: Push Docker Images
        // ====================================================================
        stage('Push Docker Images') {
            agent any
            when {
                anyOf {
                    branch 'main'
                    branch 'develop'
                }
            }
            steps {
                echo "=========================================="
                echo "STAGE 4: Pushing Docker Images"
                echo "=========================================="
                
                script {
                    withCredentials([usernamePassword(
                        credentialsId: 'docker-hub-credentials',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )]) {
                        sh '''
                            echo "Pushing backend image..."
                            docker push ${DOCKER_IMAGE_BACKEND}:${DOCKER_TAG}
                            docker push ${DOCKER_IMAGE_BACKEND}:${DOCKER_LATEST}
                            
                            echo "Pushing frontend image..."
                            docker push ${DOCKER_IMAGE_FRONTEND}:${DOCKER_TAG}
                            docker push ${DOCKER_IMAGE_FRONTEND}:${DOCKER_LATEST}
                            
                            echo "Pushing proxy image..."
                            docker push ${DOCKER_IMAGE_PROXY}:${DOCKER_TAG}
                            docker push ${DOCKER_IMAGE_PROXY}:${DOCKER_LATEST}
                        '''
                    }
                }
            }
        }
        
        // ====================================================================
        // STAGE 5: Deploy to Environment
        // ====================================================================
        stage('Deploy') {
            agent any
            when {
                branch 'main'
            }
            steps {
                echo "=========================================="
                echo "STAGE 5: Deploying to Production"
                echo "=========================================="
                
                // Deployment script would go here
                // For example: SSH to server, pull images, restart containers
                
                sh '''
                    echo "Deployment to production environment"
                    echo "Environment: ${DEPLOY_ENV}"
                    echo "Branch: ${env.BRANCH_NAME}"
                    echo "Build: ${BUILD_NUMBER}"
                    echo ""
                    echo "In a real deployment, this would:"
                    echo "1. SSH to production server"
                    echo "2. Pull latest Docker images"
                    echo "3. Run database migrations"
                    echo "4. Restart services with zero downtime"
                    echo "5. Run health checks"
                '''
            }
        }
    }
    
    // Post actions
    post {
        success {
            echo "=========================================="
            echo "✓ PIPELINE SUCCEEDED"
            echo "=========================================="
            echo "Branch: ${env.BRANCH_NAME}"
            echo "Build: #${BUILD_NUMBER}"
            echo "Environment: ${DEPLOY_ENV}"
        }
        
        failure {
            echo "=========================================="
            echo "✗ PIPELINE FAILED"
            echo "=========================================="
            echo "Branch: ${env.BRANCH_NAME}"
            echo "Build: #${BUILD_NUMBER}"
            echo "Check logs for details."
        }
        
        always {
            echo "=========================================="
            echo "Pipeline execution completed"
            echo "Duration: ${currentBuild.durationString}"
            echo "=========================================="
            
            // Clean up Docker images to save space
            sh '''
                echo "Cleaning up Docker images..."
                docker image prune -f || true
            '''
            
            // Clean workspace
            cleanWs()
        }
    }
}
