# Linux Commands Reference - DevSecOps Pipeline

## 📁 File and Directory Operations

### Navigation and Listing
```bash
# Navigate to project directory
cd /mnt/c/Users/k_omo/Documents/GitHub_New/Azure-DevSecOps-Pipeline

# List files with details
ls -la

# List only Terraform files
ls -la *.tf

# Find Terraform files recursively
find . -name "*.tf" -type f

# Navigate to infrastructure directory
cd infrastructure/

# Show current directory
pwd
```

### File Viewing and Editing
```bash
# View file contents
cat pipelines/azure-pipelines.yml

# Edit with nano editor
nano pipelines/azure-pipelines.yml

# View file with pagination
less README.md

# Search for text in files
grep -r "containerRegistry" pipelines/

# Count lines in file
wc -l pipelines/azure-pipelines.yml
```

### File Permissions and Ownership
```bash
# Make file executable
chmod +x ./gitleaks

# Change file permissions
chmod 755 scripts/deploy.sh

# View file permissions
ls -la pipelines/azure-pipelines.yml
```

## 🔧 Package Management and Installation

### APT Package Manager (Ubuntu/Debian)
```bash
# Update package lists
sudo apt update

# Install Docker
sudo apt install docker.io -y

# Install curl and wget
sudo apt install curl wget -y

# Install build tools
sudo apt install build-essential -y

# Search for packages
apt search trivy

# Remove package
sudo apt remove package-name
```

### Manual Tool Installation
```bash
# Download and install Trivy
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | sudo apt-key add -
echo "deb https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | sudo tee -a /etc/apt/sources.list.d/trivy.list
sudo apt-get update
sudo apt-get install trivy

# Download and install GitLeaks
curl -sSL https://github.com/gitleaks/gitleaks/releases/latest/download/gitleaks_8.18.4_linux_x64.tar.gz -o gitleaks.tar.gz
tar -xzf gitleaks.tar.gz
chmod +x gitleaks

# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

## 🐳 Docker Commands

### Docker Service Management
```bash
# Start Docker service
sudo service docker start

# Check Docker service status
sudo systemctl status docker

# Enable Docker to start on boot
sudo systemctl enable docker

# Add user to docker group (avoid sudo)
sudo usermod -aG docker $USER

# Test Docker installation
docker run hello-world
```

### Docker Image Operations
```bash
# Build Docker image
docker build -t myapp:latest .

# List Docker images
docker images

# Remove Docker image
docker rmi myapp:latest

# Tag image for registry
docker tag myapp:latest myregistry.azurecr.io/myapp:latest

# Push image to registry
docker push myregistry.azurecr.io/myapp:latest

# Pull image from registry
docker pull nginx:alpine
```

### Docker Container Management
```bash
# Run container
docker run -d -p 80:80 nginx:alpine

# List running containers
docker ps

# List all containers
docker ps -a

# Stop container
docker stop container_id

# Remove container
docker rm container_id

# View container logs
docker logs container_id
```

## 📊 Security Scanning Commands

### Trivy Security Scanner
```bash
# Scan Docker image for vulnerabilities
trivy image nginx:alpine

# Scan with specific output format
trivy image --format sarif --output trivy-results.sarif myapp:latest

# Scan filesystem
trivy fs .

# Scan with severity filter
trivy image --severity HIGH,CRITICAL nginx:alpine

# Update vulnerability database
trivy image --download-db-only
```

### GitLeaks Secret Detection
```bash
# Scan current directory for secrets
./gitleaks detect --source .

# Scan with specific output format
./gitleaks detect --source . --report-format sarif --report-path gitleaks-results.sarif

# Scan git history
./gitleaks detect --source . --log-level debug

# Scan specific files
./gitleaks detect --source . --verbose

# Custom configuration
./gitleaks detect --config-path .gitleaks.toml --source .
```

### TFSec Infrastructure Scanning
```bash
# Scan Terraform files
tfsec .

# Scan with specific output format
tfsec --format sarif --out tfsec-results.sarif

# Scan specific directory
tfsec infrastructure/

# Exclude specific checks
tfsec --exclude-check AWS001

# Custom configuration
tfsec --config-file .tfsec.yml
```

## ☁️ Azure CLI Commands

### Authentication and Account Management
```bash
# Login to Azure
az login

# Set default subscription
az account set --subscription "subscription-id"

# List subscriptions
az account list --output table

# Show current account
az account show

# Login to Azure Container Registry
az acr login --name myregistry
```

### Resource Management
```bash
# List resource groups
az group list --output table

# Create resource group
az group create --name rg-myproject --location eastus

# List Azure Container Registries
az acr list --resource-group rg-myproject --output table

# Create Azure Container Registry
az acr create --resource-group rg-myproject --name myregistry --sku Standard

# Enable ACR admin
az acr update --name myregistry --admin-enabled true

# Get ACR credentials
az acr credential show --name myregistry
```

### Kubernetes Operations
```bash
# Get AKS credentials
az aks get-credentials --resource-group rg-myproject --name my-aks-cluster

# List AKS clusters
az aks list --output table

# Start AKS cluster
az aks start --resource-group rg-myproject --name my-aks-cluster

# Stop AKS cluster
az aks stop --resource-group rg-myproject --name my-aks-cluster
```

## 🔄 Git Commands

### Repository Operations
```bash
# Clone repository
git clone https://github.com/user/repo.git

# Check repository status
git status

# Add files to staging
git add pipelines/azure-pipelines.yml

# Add all files
git add .

# Commit changes
git commit -m "Update pipeline configuration"

# Push changes
git push origin main
```

### Branch Management
```bash
# List branches
git branch

# Create new branch
git checkout -b feature/security-updates

# Switch branches
git checkout main

# Merge branch
git merge feature/security-updates

# Delete branch
git branch -d feature/security-updates
```

### Configuration and History
```bash
# View git configuration
git config --list

# Set user information
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# View commit history
git log --oneline

# View recent changes
git log --oneline -5

# Show file differences
git diff pipelines/azure-pipelines.yml
```

## 🔧 System Administration

### Process Management
```bash
# List running processes
ps aux

# Find specific process
ps aux | grep docker

# Kill process by PID
sudo kill 1234

# Kill process by name
sudo pkill docker

# Monitor system resources
top

# Monitor disk usage
df -h

# Monitor memory usage
free -h
```

### Network Operations
```bash
# Test network connectivity
ping google.com

# Download file
wget https://example.com/file.tar.gz

# Download with curl
curl -O https://example.com/file.tar.gz

# Check listening ports
sudo netstat -tlnp

# Test port connectivity
telnet localhost 80
```

### File Compression and Archives
```bash
# Create tar archive
tar -czf backup.tar.gz directory/

# Extract tar archive
tar -xzf backup.tar.gz

# Create zip archive
zip -r backup.zip directory/

# Extract zip archive
unzip backup.zip

# View archive contents
tar -tzf backup.tar.gz
```

## 🛠️ Pipeline Debugging Commands

### Log Analysis
```bash
# View system logs
sudo journalctl -u docker

# Follow log file
tail -f /var/log/syslog

# Search in logs
grep "error" /var/log/syslog

# View last 100 lines
tail -n 100 /var/log/syslog
```

### Environment Variables
```bash
# Set environment variable
export ACR_NAME=myregistry

# View environment variables
env

# View specific variable
echo $PATH

# Unset variable
unset ACR_NAME
```

### Performance Monitoring
```bash
# Check disk space
du -sh /path/to/directory

# Monitor real-time system stats
iostat 1

# Network monitoring
iftop

# Check system uptime
uptime

# View system information
uname -a
```