#!/bin/bash

###############################################################################
# Docker Installation Script for Ubuntu/Debian Linux
# This script automates the installation of Docker Engine and Docker Compose
###############################################################################

# Exit immediately if a command exits with a non-zero status
set -e

# Print each command before executing (for debugging)
set -x

echo "========================================================================"
echo "         Docker Installation Script for Ubuntu/Debian Linux"
echo "========================================================================"
echo ""

# Function to check if script is run with sudo/root privileges
check_root() {
    if [ "$EUID" -ne 0 ]; then
        echo "ERROR: This script must be run with sudo or as root."
        echo "Usage: sudo bash docker_install.sh"
        exit 1
    fi
}

# Function to detect OS version
detect_os() {
    echo "[STEP 1/7] Detecting operating system..."
    
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        OS_VERSION=$VERSION_ID
        echo "Detected OS: $OS $OS_VERSION"
    else
        echo "ERROR: Cannot detect OS. /etc/os-release not found."
        exit 1
    fi
    
    if [[ "$OS" != "ubuntu" && "$OS" != "debian" ]]; then
        echo "ERROR: This script is designed for Ubuntu/Debian only."
        echo "Your OS: $OS"
        exit 1
    fi
}

# Function to update package index
update_packages() {
    echo ""
    echo "[STEP 2/7] Updating package index..."
    apt-get update -y
    echo "Package index updated successfully."
}

# Function to install prerequisites
install_prerequisites() {
    echo ""
    echo "[STEP 3/7] Installing prerequisites (curl, gnupg, ca-certificates)..."
    apt-get install -y \
        curl \
        gnupg \
        ca-certificates \
        lsb-release
    echo "Prerequisites installed successfully."
}

# Function to add Docker's official GPG key
add_docker_gpg_key() {
    echo ""
    echo "[STEP 4/7] Adding Docker's official GPG key..."
    
    # Create directory for keyrings if it doesn't exist
    install -m 0755 -d /etc/apt/keyrings
    
    # Download and add Docker's GPG key
    curl -fsSL https://download.docker.com/linux/$OS/gpg | \
        gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    
    # Set proper permissions
    chmod a+r /etc/apt/keyrings/docker.gpg
    
    echo "Docker GPG key added successfully."
}

# Function to set up Docker repository
setup_docker_repository() {
    echo ""
    echo "[STEP 5/7] Setting up Docker repository..."
    
    # Get the architecture (amd64, arm64, etc.)
    ARCH=$(dpkg --print-architecture)
    
    # Add Docker repository to sources list
    echo \
      "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS \
      $(lsb_release -cs) stable" | \
      tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Update package index again with new repository
    apt-get update -y
    
    echo "Docker repository configured successfully."
}

# Function to install Docker Engine
install_docker() {
    echo ""
    echo "[STEP 6/7] Installing Docker Engine..."
    
    # Install Docker Engine, CLI, and containerd
    apt-get install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin
    
    echo "Docker Engine installed successfully."
}

# Function to verify Docker installation
verify_docker_installation() {
    echo ""
    echo "[STEP 7/7] Verifying Docker installation..."
    
    # Start Docker service
    systemctl start docker
    systemctl enable docker
    
    # Check Docker version
    echo "Docker version:"
    docker --version
    
    # Check Docker Compose version
    echo "Docker Compose version:"
    docker compose version
    
    # Run test container to verify everything works
    echo ""
    echo "Running test container (hello-world)..."
    if docker run --rm hello-world; then
        echo ""
        echo "✓ Docker is working correctly!"
    else
        echo ""
        echo "✗ Docker test failed. Please check the installation."
        exit 1
    fi
}

# Function to add current user to docker group (optional, for non-root usage)
setup_docker_group() {
    echo ""
    echo "[BONUS] Setting up docker group for non-root access..."
    
    # Create docker group if it doesn't exist
    if ! getent group docker > /dev/null 2>&1; then
        groupadd docker
    fi
    
    # Add current user (who ran sudo) to docker group
    if [ -n "$SUDO_USER" ]; then
        usermod -aG docker $SUDO_USER
        echo "User $SUDO_USER added to docker group."
        echo "NOTE: You need to log out and back in (or run 'newgrp docker') for this to take effect."
    else
        echo "No SUDO_USER detected. Skipping user group addition."
    fi
}

# Main execution
main() {
    echo "Starting Docker installation..."
    echo ""
    
    check_root
    detect_os
    update_packages
    install_prerequisites
    add_docker_gpg_key
    setup_docker_repository
    install_docker
    verify_docker_installation
    setup_docker_group
    
    echo ""
    echo "========================================================================"
    echo "         Docker Installation Completed Successfully!"
    echo "========================================================================"
    echo ""
    echo "Next steps:"
    echo "1. Log out and back in (or run 'newgrp docker') if you want to use Docker without sudo"
    echo "2. Test with: docker run hello-world"
    echo "3. Check Docker info: docker info"
    echo ""
}

# Run the main function
main
