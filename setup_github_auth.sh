#!/bin/bash

###############################################################################
# GitHub Authentication Setup Helper Script
###############################################################################

echo "========================================================================"
echo "         GitHub Authentication Setup"
echo "========================================================================"
echo ""

# Function to display the public key
display_public_key() {
    echo "Your SSH Public Key:"
    echo "========================================================================"
    cat ~/.ssh/id_ed25519.pub
    echo "========================================================================"
    echo ""
}

# Function to test SSH connection
test_ssh_connection() {
    echo "Testing SSH connection to GitHub..."
    echo ""
    
    if ssh -T git@github.com 2>&1 | grep -q "successfully authenticated"; then
        echo "✓ SSH authentication successful!"
        return 0
    else
        echo "✗ SSH authentication failed."
        echo ""
        echo "Possible reasons:"
        echo "1. SSH key not added to GitHub account"
        echo "2. Network connectivity issues"
        echo "3. SSH agent not running"
        echo ""
        return 1
    fi
}

# Function to setup remote URL
setup_remote_url() {
    echo "Setting up Git remote URL to use SSH..."
    
    # Check current remote
    CURRENT_REMOTE=$(git remote get-url origin)
    echo "Current remote: $CURRENT_REMOTE"
    
    # Change to SSH URL
    git remote set-url origin git@github.com:usamian/Atlas-AI-Project.git
    
    NEW_REMOTE=$(git remote get-url origin)
    echo "New remote: $NEW_REMOTE"
    echo "✓ Remote URL updated to SSH"
}

# Function to push to GitHub
push_to_github() {
    echo ""
    echo "Pushing to GitHub..."
    echo ""
    
    if git push origin devops-setup; then
        echo ""
        echo "✓ Successfully pushed to GitHub!"
        echo ""
        echo "View your branch at:"
        echo "https://github.com/usamian/Atlas-AI-Project/tree/devops-setup"
    else
        echo ""
        echo "✗ Push failed. Please check the error message above."
    fi
}

# Main execution
main() {
    display_public_key
    
    echo "INSTRUCTIONS:"
    echo "1. Copy the public key shown above"
    echo "2. Go to: https://github.com/settings/keys"
    echo "3. Click 'New SSH key'"
    echo "4. Paste the key and save"
    echo ""
    
    read -p "Press Enter after you've added the key to GitHub..."
    
    echo ""
    if test_ssh_connection; then
        setup_remote_url
        push_to_github
    else
        echo ""
        echo "Please try again after adding the SSH key to GitHub."
    fi
}

main
