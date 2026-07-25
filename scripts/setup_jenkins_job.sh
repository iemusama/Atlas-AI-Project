#!/bin/bash

###############################################################################
# Jenkins Multibranch Pipeline Setup Script
# Creates a multibranch pipeline job in Jenkins
###############################################################################

echo "========================================================================"
echo "         Jenkins Multibranch Pipeline Setup"
echo "========================================================================"
echo ""

# Configuration
JENKINS_URL="http://localhost:8080"
JENKINS_USER="admin"
JENKINS_API_TOKEN="${JENKINS_API_TOKEN:-}"
JOB_NAME="atlas-ai-project"
GITHUB_REPO="https://github.com/usamian/Atlas-AI-Project.git"

# Function to check if Jenkins is running
check_jenkins() {
    echo "Checking if Jenkins is running..."
    if curl -s -o /dev/null -w "%{http_code}" "${JENKINS_URL}" | grep -q "200\|403"; then
        echo "✓ Jenkins is running at ${JENKINS_URL}"
        return 0
    else
        echo "✗ Jenkins is not accessible at ${JENKINS_URL}"
        echo "Please start Jenkins first: docker compose up -d jenkins"
        return 1
    fi
}

# Function to create multibranch pipeline using Jenkins CLI
create_multibranch_pipeline() {
    echo ""
    echo "Creating multibranch pipeline job..."
    
    # Create job configuration XML
    cat << 'JOBEOF' > /tmp/multibranch-config.xml
<?xml version='1.1' encoding='UTF-8'?>
<org.jenkinsci.plugins.workflow.multibranch.WorkflowMultiBranchProject plugin="workflow-multibranch@2.26">
  <actions/>
  <description>Atlas AI Project - Multibranch Pipeline for CI/CD</description>
  <properties>
    <org.jenkinsci.plugins.pipeline.modeldefinition.agentImpl.OneShotBuildTagProperty plugin="pipeline-model-extensions@2.3"/>
  </properties>
  <views>
    <org.jenkinsci.plugins.workflow.job.views.WorkflowJobProperty plugin="workflow-job@2.40">
      <views>
        <org.jenkinsci.plugins.workflow.job.views.WorkflowRunGraphProperty plugin="workflow-job@2.40"/>
      </views>
    </org.jenkinsci.plugins.workflow.job.views.WorkflowJobProperty>
  </views>
  <viewsTabBar class="hudson.views.DefaultViewsTabBar"/>
  <folderViews class="jenkins.branch.MultiBranchProject$FolderViewsImpl">
    <owner reference="../../.."/>
  </folderViews>
  <triggers>
    <com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger plugin="cloudbees-folder@6.815">
      <specs>
        <com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger_-TriggerSpec>
          <interval>1m</interval>
        </com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger_-TriggerSpec>
      </specs>
    </com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger>
  </triggers>
  <disabled>false</disabled>
  <sources class="jenkins.branch.MultiBranchProject$BranchSourceList" plugin="branch-api@2.6.0">
    <data>
      <jenkins.branch.BranchSource>
        <source class="org.jenkinsci.plugins.github_branch_source.GitHubSCMSource" plugin="github-branch-source@2.11.1">
          <id>atlas-ai</id>
          <credentialsId>github-credentials</credentialsId>
          <repoOwner>usamian</repoOwner>
          <repository>Atlas-AI-Project</repository>
          <traits>
            <org.jenkinsci.plugins.github_branch_source.BranchDiscoveryTrait>
              <strategyId>1</strategyId>
            </org.jenkinsci.plugins.github_branch_source.BranchDiscoveryTrait>
            <org.jenkinsci.plugins.github_branch_source.OriginPullRequestTrait>
              <strategyId>1</strategyId>
            </org.jenkinsci.plugins.github_branch_source.OriginPullRequestTrait>
            <org.jenkinsci.plugins.github_branch_source.ForkPullRequestDiscoveryTrait>
              <strategyId>1</strategyId>
              <trust class="org.jenkinsci.plugins.github_branch_source.ForkPullRequestDiscoveryTrait$TrustContributors"/>
            </org.jenkinsci.plugins.github_branch_source.ForkPullRequestDiscoveryTrait>
          </traits>
        </source>
        <strategy class="jenkins.branch.DefaultBranchPropertyStrategy">
          <properties class="empty-list"/>
        </strategy>
      </jenkins.branch.BranchSource>
    </data>
    <owner reference="../../.."/>
  </sources>
  <factory class="org.jenkinsci.plugins.workflow.multibranch.WorkflowBranchProjectFactory">
    <owner reference="../../.."/>
    <scriptPath>Jenkinsfile</scriptPath>
  </factory>
  <orphanedItemStrategy class="com.cloudbees.hudson.plugins.folder.computed.DefaultOrphanedItemStrategy" plugin="cloudbees-folder@6.815">
    <pruneDeadBranches>true</pruneDeadBranches>
    <daysToKeep>30</daysToKeep>
    <numToKeep>10</numToKeep>
  </orphanedItemStrategy>
  <triggers>
    <com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger plugin="cloudbees-folder@6.815">
      <specs>
        <com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger_-TriggerSpec>
          <interval>1m</interval>
        </com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger_-TriggerSpec>
      </specs>
    </com.cloudbees.hudson.plugins.folder.computed.PeriodicFolderTrigger>
  </triggers>
  <noTriggerProperties>
    <empty/>
  </noTriggerProperties>
</org.jenkinsci.plugins.workflow.multibranch.WorkflowMultiBranchProject>
JOBEOF

    echo "Job configuration created."
    echo ""
    echo "To create this job in Jenkins:"
    echo "1. Go to ${JENKINS_URL}"
    echo "2. Click 'New Item'"
    echo "3. Enter name: ${JOB_NAME}"
    echo "4. Select 'Multibranch Pipeline'"
    echo "5. Click 'OK'"
    echo "6. Under 'Branch Sources':"
    echo "   - Add 'GitHub' source"
    echo "   - Enter repository: ${GITHUB_REPO}"
    echo "   - Add credentials: 'github-credentials'"
    echo "7. Under 'Scan Multibranch Pipeline Triggers':"
    echo "   - Check 'Periodically if not otherwise run'"
    echo "   - Set interval: 1 minute"
    echo "8. Save the configuration"
}

# Main execution
main() {
    if check_jenkins; then
        create_multibranch_pipeline
        
        echo ""
        echo "========================================================================"
        echo "         Setup Complete!"
        echo "========================================================================"
        echo ""
        echo "Next steps:"
        echo "1. Configure credentials in Jenkins:"
        echo "   - github-credentials"
        echo "   - docker-hub-credentials"
        echo "   - sonarqube-token"
        echo "2. Install required plugins:"
        echo "   - GitHub Branch Source"
        echo "   - SonarQube Scanner"
        echo "   - Docker Pipeline"
        echo "3. The pipeline will automatically detect branches with Jenkinsfile"
    fi
}

main
