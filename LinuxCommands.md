# Linux Commands Reference - Azure DevSecOps Pipeline

## Purpose

This document provides a reference for Linux, Docker, Git, Azure CLI, and security scanning commands relevant to the Azure DevSecOps Pipeline personal lab.

The commands include troubleshooting procedures and illustrative examples. Not every command represents an activity executed during the original lab.

Review environment-specific requirements and permissions before execution.

## 1. File and Directory Operations

### Navigation and Listing

```bash
# Navigate to the project directory
cd Azure-DevSecOps-Pipeline

# List files, including hidden files
ls -la

# List Terraform files
ls -la *.tf

# Find Terraform files recursively
find . -name "*.tf" -type f

# Navigate to the infrastructure directory
cd infrastructure/

# Display the current directory
pwd
```

### File Viewing and Editing

Run the following commands from the repository root.

```bash
# View pipeline configuration
cat pipelines/azure-pipelines.yml

# Edit pipeline configuration
nano pipelines/azure-pipelines.yml

# View documentation with pagination
less README.md

# Search for registry references
grep -r "acrName" pipelines/

# Count lines in the pipeline configuration
wc -l pipelines/azure-pipelines.yml
```

### File Permissions

```bash
# Make the Gitleaks binary executable
chmod +x ./gitleaks

# Review file permissions
ls -l pipelines/azure-pipelines.yml

# Display file ownership and permissions
stat pipelines/azure-pipelines.yml
```

**Security consideration:** Apply only the permissions required. Avoid unrestricted permissions such as `chmod 777`.

## 2. Package Management

### APT Package Manager - Ubuntu and Debian

```bash
# Refresh package information
sudo apt update

# Review available package upgrades
apt list --upgradable

# Install Docker
sudo apt install docker.io

# Install download utilities
sudo apt install curl wget

# Install build utilities
sudo apt install build-essential

# Search for a package
apt search trivy

# Review package information
apt show curl

# Remove a package
sudo apt remove package-name
```

`apt update` refreshes package metadata. It does not install available software upgrades.

### Security Tool Installation

The original pipeline uses package management for Trivy and a direct release download for Gitleaks.

The historical Trivy installation uses `apt-key`, which is deprecated. For new installations, follow the current vendor instructions using a dedicated repository signing keyring.

Official installation references:

- [Trivy Installation](https://trivy.dev/latest/getting-started/installation/)
- [Gitleaks Releases](https://github.com/gitleaks/gitleaks/releases)
- [Azure CLI Installation](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli-linux)

**Security considerations:**

- Download tools from trusted sources.
- Select approved software versions.
- Verify checksums or signatures where available.
- Review installation scripts before executing them with elevated privileges.
- Avoid relying on historical installation commands without checking current requirements.

## 3. Docker Commands

### Docker Service Management

```bash
# Start Docker in a compatible WSL environment
sudo service docker start

# Check Docker service status
sudo service docker status

# Check Docker status on systemd-enabled systems
sudo systemctl status docker

# Enable Docker at startup on systemd-enabled systems
sudo systemctl enable docker

# Display Docker environment information
docker info

# Test Docker functionality
docker run --rm hello-world
```

Service management commands depend on the Linux distribution and WSL configuration.

### Docker Group Membership

```bash
# Review current group membership
groups

# Add the current user to the Docker group
sudo usermod -aG docker "$USER"
```

**Security consideration:** Docker group membership can provide root-equivalent privileges. Grant membership only to authorized users and service accounts.

A new login session may be required for group membership changes to take effect.

### Docker Image Operations

```bash
# Build an image from a reviewed application directory
docker build -t myapp:latest .

# List local images
docker images

# Inspect an image
docker image inspect myapp:latest

# Remove a specific image
docker rmi myapp:latest

# Tag an image for Azure Container Registry
docker tag myapp:latest myregistry.azurecr.io/myapp:latest

# Push an image to the registry
docker push myregistry.azurecr.io/myapp:latest

# Pull a container image
docker pull nginx:alpine
```

**Security considerations:**

- Review the Docker build context before building.
- Exclude credentials, Terraform state, Git metadata, and unrelated files.
- Use trusted base images.
- Consider immutable image digests and build-specific tags.
- Scan images before publishing.

### Docker Container Management

```bash
# Run NGINX with a locally accessible port
docker run -d -p 127.0.0.1:8080:80 nginx:alpine

# List running containers
docker ps

# List all containers
docker ps -a

# View container logs
docker logs container_id

# Inspect container configuration
docker inspect container_id

# Stop a specific container
docker stop container_id

# Remove a specific container
docker rm container_id
```

Binding to `127.0.0.1` restricts the published port to the local host under normal Docker networking behavior.

Review container network exposure before making services externally accessible.

## 4. Security Scanning Commands

### Trivy - Container Vulnerability Scanning

```bash
# Display installed version
trivy --version

# Scan a container image
trivy image nginx:alpine

# Scan an image and filter displayed severities
trivy image --severity HIGH,CRITICAL nginx:alpine

# Generate a SARIF report
trivy image --format sarif --output trivy-results.sarif myapp:latest

# Scan a filesystem
trivy fs .

# Download the vulnerability database
trivy image --download-db-only
```

### Illustrative Security Enforcement

```bash
# Return a nonzero exit status for HIGH or CRITICAL findings
trivy image --severity HIGH,CRITICAL --exit-code 1 myapp:latest
```

The original project pipeline uses non-blocking vulnerability scanning. The enforcement command above represents a potential future enhancement.

Severity filtering alone does not establish pipeline enforcement.

### Gitleaks - Secret Detection

The following examples use the command syntax associated with the historical Gitleaks version referenced in the project.

```bash
# Display installed version
./gitleaks version

# Scan repository history
./gitleaks detect --source . --redact

# Scan current directory contents without Git history
./gitleaks detect --source . --no-git --redact

# Generate a SARIF report
./gitleaks detect --source . --redact \
  --report-format sarif \
  --report-path gitleaks-results.sarif

# Use a custom configuration
./gitleaks detect --source . \
  --config .gitleaks.toml \
  --redact
```

**Security considerations:**

- Redact sensitive values from scan output.
- Protect security reports from unauthorized access.
- Investigate confirmed credential exposures.
- Revoke or rotate exposed credentials.
- Review command syntax when upgrading Gitleaks.

The original pipeline suppresses nonzero Gitleaks exit statuses. Enforced secret detection remains a future enhancement.

### Infrastructure as Code Security Scanning

TFSec and Checkov provide infrastructure security assessment capabilities.

```bash
# Scan Terraform configuration using TFSec
tfsec infrastructure/

# Generate a TFSec SARIF report
tfsec --format sarif --out tfsec-results.sarif infrastructure/

# Scan Terraform configuration using Checkov
checkov -d infrastructure/
```

These commands are illustrative references. Automated infrastructure security scanning is not implemented in the current pipeline.

## 5. Azure CLI Commands

### Authentication and Subscription Management

```bash
# Authenticate to Azure
az login

# List available subscriptions
az account list --output table

# Display the active subscription
az account show --output table

# Select the appropriate subscription
az account set --subscription "<subscription-id>"

# Authenticate to Azure Container Registry
az acr login --name "<registry-name>"
```

Always confirm the active subscription before creating, modifying, or deleting Azure resources.

### Resource Management

```bash
# List resource groups
az group list --output table

# List resources in a specific resource group
az resource list --resource-group "<resource-group>" --output table

# Create a resource group
az group create --name rg-myproject --location eastus

# List container registries
az acr list --resource-group "<resource-group>" --output table

# Review container registry configuration
az acr show --name "<registry-name>" --output table

# List repositories within a registry
az acr repository list --name "<registry-name>" --output table
```

Creating Azure resources may incur charges.

### Container Registry Security

```bash
# Review administrator access configuration
az acr show --name "<registry-name>" \
  --query adminUserEnabled

# Review public network access configuration
az acr show --name "<registry-name>" \
  --query publicNetworkAccess
```

The original lab troubleshooting process included enabling ACR administrator access. Production implementations should prefer appropriately scoped identity-based authentication.

Avoid displaying registry passwords in terminal output or pipeline logs.

### Kubernetes Operations

```bash
# List AKS clusters
az aks list --output table

# Review cluster configuration
az aks show \
  --resource-group "<resource-group>" \
  --name "<aks-cluster-name>"

# Retrieve cluster access configuration
az aks get-credentials \
  --resource-group "<resource-group>" \
  --name "<aks-cluster-name>"

# Start an AKS cluster
az aks start \
  --resource-group "<resource-group>" \
  --name "<aks-cluster-name>"

# Stop an AKS cluster
az aks stop \
  --resource-group "<resource-group>" \
  --name "<aks-cluster-name>"
```

Protect Kubernetes access configuration and verify the active Kubernetes context before executing cluster commands.

Stopping a cluster does not necessarily eliminate all associated Azure charges.

## 6. Terraform Commands

Run these commands from the infrastructure directory.

```bash
# Initialize Terraform
terraform init

# Check configuration formatting
terraform fmt -check

# Validate Terraform configuration
terraform validate

# Review proposed infrastructure changes
terraform plan

# Apply reviewed infrastructure changes
terraform apply

# Display the current workspace
terraform workspace show

# List resources recorded in state
terraform state list

# Review proposed resource destruction
terraform plan -destroy

# Destroy reviewed project infrastructure
terraform destroy
```

**Security considerations:**

- Protect Terraform state and plan files.
- Review proposed changes before applying them.
- Confirm the correct subscription and workspace.
- Preserve the Terraform dependency lock file.
- Do not commit sensitive state or plan files.
- Use appropriately protected remote state for shared environments.

Successful Terraform validation does not establish security compliance.

## 7. Git Commands

### Repository Operations

```bash
# Clone the project repository
git clone https://github.com/komodt01/Azure-DevSecOps-Pipeline.git

# Review repository status
git status

# Review unstaged changes
git diff

# Stage a specific file
git add pipelines/azure-pipelines.yml

# Review staged changes
git diff --cached

# Commit reviewed changes
git commit -m "Update pipeline configuration"

# Push committed changes
git push origin main
```

Review staged files before committing. Avoid staging credentials, Terraform state, security reports, or unrelated files.

### Branch Management

```bash
# List branches
git branch

# Create and switch to a feature branch
git checkout -b feature/security-updates

# Switch to the main branch
git checkout main

# Merge a reviewed feature branch
git merge feature/security-updates

# Delete a merged local branch
git branch -d feature/security-updates
```

Production environments should use appropriate branch protection, review requirements, and approval policies.

### Configuration and History

```bash
# Review Git configuration
git config --list

# Configure Git username
git config --global user.name "Your Name"

# Configure Git email
git config --global user.email "your.email@example.com"

# Review commit history
git log --oneline

# Review five recent commits
git log --oneline -5
```

Git configuration and commit history may contain personal or environment-specific information. Review output before sharing it publicly.

## 8. Linux System Administration

### Process Management

```bash
# List running processes
ps aux

# Identify Docker processes
pgrep -a docker

# Monitor system resources
top

# Request termination of a specific process
kill 1234
```

Verify process ownership and purpose before terminating a process. Avoid terminating all processes matching a name without reviewing their dependencies.

### Resource Monitoring

```bash
# Display filesystem usage
df -h

# Display memory usage
free -h

# Review directory disk usage
du -sh /path/to/directory

# Display system uptime
uptime

# Display system information
uname -a
```

### Network Operations

```bash
# Test basic network connectivity
ping -c 4 example.com

# Review listening TCP and UDP sockets
sudo ss -tulnp

# Test HTTP connectivity to a local service
curl -I http://localhost:8080

# Download a file
curl -fLO https://example.com/file.tar.gz
```

Network connectivity does not independently establish that authentication, authorization, or application security controls are working correctly.

### File Compression and Archives

```bash
# Create a compressed archive
tar -czf backup.tar.gz directory/

# Review archive contents
tar -tzf backup.tar.gz

# Extract an archive
tar -xzf backup.tar.gz

# Create a ZIP archive
zip -r backup.zip directory/

# Extract a ZIP archive
unzip backup.zip
```

Review archive contents and sources before extraction. Ensure backups do not unintentionally contain credentials or other sensitive information.

## 9. Pipeline Troubleshooting

### Log Analysis

```bash
# Review Docker service logs on systemd-enabled systems
sudo journalctl -u docker

# Review recent Docker service logs
sudo journalctl -u docker -n 100

# Follow system logs where available
tail -f /var/log/syslog

# Search for errors in a log file
grep -i "error" /var/log/syslog
```

Log locations and availability depend on the Linux distribution and logging configuration.

### Environment Variables

```bash
# Set a non-sensitive environment variable
export ACR_NAME=myregistry

# Display a specific non-sensitive variable
echo "$ACR_NAME"

# Display executable search paths
echo "$PATH"

# Remove an environment variable
unset ACR_NAME
```

Avoid printing all environment variables in pipeline logs because they may contain credentials, access tokens, or sensitive configuration.

### Performance Monitoring

```bash
# Review process and resource utilization
top

# Review disk I/O statistics when sysstat is installed
iostat 1

# Review network utilization when iftop is installed
sudo iftop
```

These commands may require additional packages or elevated permissions.

## 10. Security Architecture Takeaways

- Apply least privilege when managing Linux systems and build agents.
- Protect credentials, environment variables, and configuration files.
- Review container build contexts and network exposure.
- Distinguish security detection from security enforcement.
- Protect Terraform state and security scan reports.
- Verify the target environment before modifying or deleting resources.
- Review tool versions and installation integrity.
- Treat successful command execution as separate from security control validation.

## Supporting Documentation

- [Project Overview](README.md)
- [Lessons Learned](LessonsLearned.md)
- [Technology Overview](technology.md)
- [Resource Teardown Guide](teardown.md)

## Scope and Limitations

This document is a technical command reference associated with a personal DevSecOps lab.

It includes historical troubleshooting commands and recommended examples. It does not establish that every command was executed or that every security control was implemented and validated.

Review current vendor documentation and environment-specific requirements before using these commands.
