###############################################################################
# Jenkins Declarative Pipeline
# This pipeline automates:
#   1. Checking out code from GitHub
#   2. Running SonarQube code quality analysis
#   3. Building a Docker image
###############################################################################

# Pipeline declaration - the main wrapper
pipeline {
    
    # Agent: Where the pipeline runs
    agent any
    
    # Environment variables (global for all stages)
    environment {
        // Docker Hub credentials (for pushing images)
        DOCKER_HUB_CREDS = credentials('docker-hub-credentials')
        DOCKER_IMAGE = "usamian/atlas-ai-project"
        DOCKER_TAG = "${BUILD_NUMBER}"
        
        // SonarQube server details
        SONARQUBE_URL = "http://sonarqube:9000"
        SONARQUBE_TOKEN = credentials('sonarqube-token')
        
        // GitHub repository
        GIT_REPO = "https://github.com/usamian/Atlas-AI-Project.git"
    }
    
    // Triggers: When should this pipeline run?
    triggers {
        // Run automatically when code is pushed to GitHub
        githubPush()
    }
    
    // Options: Pipeline configuration
    options {
        // Keep only last 10 builds (saves disk space)
        buildDiscarder(logRotator(numToKeepStr: '10'))
        
        // Disable concurrent builds (prevents conflicts)
        disableConcurrentBuilds()
        
        // Add timestamps to console output
        timestamps()
        
        // Timeout: If pipeline takes more than 1 hour, stop it
        timeout(time: 1, unit: 'HOURS')
    }
    
    // Stages: The main pipeline workflow
    stages {
        
        // ---------------------------------------------------------------------
        // STAGE 1: Checkout Code from GitHub
        // ---------------------------------------------------------------------
        stage('Checkout Code') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 1: Checking out code from GitHub"
                echo "=========================================="
                
                // Checkout code from GitHub repository
                checkout([
                    $class: 'GitSCM',
                    branches: [[name: '*/main']],
                    userRemoteConfigs: [[
                        url: env.GIT_REPO,
                        credentialsId: 'github-credentials'
                    ]]
                ])
                
                // Display what files were checked out
                echo "Files in workspace:"
                sh 'ls -la'
                
                // Display Git commit information
                echo "Git Commit:"
                sh 'git rev-parse HEAD'
                sh 'git log -1 --pretty=format:"%h - %an, %ar : %s"'
            }
        }
        
        // ---------------------------------------------------------------------
        // STAGE 2: Code Quality Analysis with SonarQube
        // ---------------------------------------------------------------------
        stage('SonarQube Analysis') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 2: Running SonarQube Analysis"
                echo "=========================================="
                
                // Install SonarQube Scanner (if not already installed)
                // SonarQube Scanner is a tool that analyzes code and sends results to SonarQube
                sh '''
                    # Check if sonar-scanner is installed
                    if ! command -v sonar-scanner &> /dev/null; then
                        echo "Installing SonarQube Scanner..."
                        wget https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-5.0.1.3006-linux.zip
                        unzip sonar-scanner-cli-5.0.1.3006-linux.zip
                        export PATH=$PATH:$WORKSPACE/sonar-scanner-5.0.1.3006-linux/bin
                    else
                        echo "SonarQube Scanner already installed"
                    fi
                '''
                
                // Run SonarQube analysis
                // This scans the code for bugs, vulnerabilities, code smells
                withSonarQubeEnv('SonarQube-Server') {
                    sh '''
                        sonar-scanner \
                        -Dsonar.projectKey=atlas-ai-project \
                        -Dsonar.sources=src/ \
                        -Dsonar.host.url=http://sonarqube:9000 \
                        -Dsonar.login=${SONARQUBE_TOKEN} \
                        -Dsonar.python.version=3.11 \
                        -Dsonar.sourceEncoding=UTF-8
                    '''
                }
                
                echo "SonarQube analysis completed."
                echo "View results at: http://localhost:9000/dashboard?id=atlas-ai-project"
            }
        }
        
        // ---------------------------------------------------------------------
        // STAGE 3: Build Docker Image
        // ---------------------------------------------------------------------
        stage('Build Docker Image') {
            agent any
            steps {
                echo "=========================================="
                echo "STAGE 3: Building Docker Image"
                echo "=========================================="
                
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
                
                // Build Docker image with tag
                // The Dockerfile should be in the root of your project
                sh '''
                    echo "Building Docker image..."
                    docker build -t ${DOCKER_IMAGE}:${DOCKER_TAG} .
                    docker build -t ${DOCKER_IMAGE}:latest .
                '''
                
                // Push image to Docker Hub (optional)
                withCredentials([usernamePassword(
                    credentialsId: 'docker-hub-credentials',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    sh '''
                        echo "Pushing Docker image to Docker Hub..."
                        docker push ${DOCKER_IMAGE}:${DOCKER_TAG}
                        docker push ${DOCKER_IMAGE}:latest
                    '''
                }
                
                // List built images
                sh 'docker images | grep atlas-ai-project'
                
                echo "Docker image built successfully: ${DOCKER_IMAGE}:${DOCKER_TAG}"
            }
        }
    }
    
    // Post: Actions to run after all stages complete
    post {
        // If pipeline succeeds
        success {
            echo "=========================================="
            echo "✓ PIPELINE SUCCEEDED"
            echo "=========================================="
            echo "Build #${BUILD_NUMBER} completed successfully."
            echo "Docker Image: ${DOCKER_IMAGE}:${DOCKER_TAG}"
        }
        
        // If pipeline fails
        failure {
            echo "=========================================="
            echo "✗ PIPELINE FAILED"
            echo "=========================================="
            echo "Build #${BUILD_NUMBER} failed. Check logs for details."
        }
        
        // Always run (success or failure)
        always {
            echo "=========================================="
            echo "Pipeline execution completed"
            echo "Duration: ${currentBuild.durationString}"
            echo "=========================================="
            
            // Clean up workspace
            cleanWs()
        }
    }
}
