# Technology Overview - DevSecOps Pipeline

## 🏗️ Architecture Components

### Azure DevOps
**What it is**: Microsoft's cloud-based DevOps platform providing CI/CD pipeline capabilities
**How it works**: 
- Orchestrates the entire pipeline execution
- Manages source code, work items, and releases
- Provides hosted and self-hosted build agents
- Integrates with Azure services through service connections

**Key Features Used**:
- YAML-based pipeline definitions
- Service connections for secure Azure authentication
- Artifact management and reporting
- Self-hosted agent pools

### Azure Container Registry (ACR)
**What it is**: Private Docker container registry service in Azure
**How it works**:
- Stores Docker images with geo-replication
- Integrates with Azure security services
- Provides vulnerability scanning capabilities
- Supports Helm charts and OCI artifacts

**Integration Points**:
- Pipeline pushes built images to ACR
- Images are scanned for vulnerabilities before deployment
- AKS pulls images from ACR during deployment

### Azure Kubernetes Service (AKS)
**What it is**: Managed Kubernetes cluster service in Azure
**How it works**:
- Provides orchestrated container deployment platform
- Automatically manages cluster infrastructure
- Integrates with Azure monitoring and security services
- Supports advanced networking and security policies

**Deployment Features**:
- Blue-green deployments for zero downtime
- Horizontal pod autoscaling
- Network policies for micro-segmentation
- Integration with Azure AD for RBAC

### Infrastructure as Code (Terraform)
**What it is**: Infrastructure provisioning tool using declarative configuration
**How it works**:
- Defines infrastructure in code using HCL syntax
- Maintains state of deployed resources
- Provides plan/apply workflow for changes
- Supports multiple cloud providers

**Components Managed**:
```hcl
resource "azurerm_resource_group" "main" {
  name     = "rg-mydevsecops"
  location = "East US"
}

resource "azurerm_container_registry" "acr" {
  name                = "mydevsecopsacr"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  sku                = "Premium"
  admin_enabled      = true
}
```

## 🛡️ Security Scanning Technologies

### TFSec (Terraform Security Scanner)
**What it is**: Static analysis tool for Terraform code security
**How it works**:
- Parses Terraform files and detects security issues
- Uses pre-defined rules for common misconfigurations
- Generates reports in multiple formats (JSON, SARIF, JUnit)
- Integrates with CI/CD pipelines for automated scanning

**Example Detection**:
```bash
# Scans for unencrypted storage accounts
tfsec --format sarif --out tfsec-results.sarif infrastructure/
```

### GitLeaks (Secret Detection)
**What it is**: Tool for detecting hardcoded secrets in git repositories
**How it works**:
- Scans git history and current files for patterns
- Uses regex patterns and entropy analysis
- Detects API keys, passwords, tokens, and certificates
- Provides detailed reporting with line-level precision

**Detection Capabilities**:
- AWS access keys and secrets
- Database connection strings
- API tokens and passwords
- Private keys and certificates

### Trivy (Container Vulnerability Scanner)
**What it is**: Comprehensive vulnerability scanner for containers and filesystems
**How it works**:
- Downloads vulnerability databases
- Scans OS packages and application dependencies
- Detects misconfigurations in container images
- Supports multiple output formats and severity filtering

**Scanning Process**:
```bash
# Scan container image for vulnerabilities
trivy image --format sarif --output trivy-results.sarif myapp:latest
```

## 🔄 Pipeline Workflow

### 1. Trigger Phase
```yaml
trigger:
- main
```
- Git push to main branch initiates pipeline
- Manual triggers available through Azure DevOps UI
- Scheduled triggers possible for regular security scans

### 2. Build Agent Selection
```yaml
pool: Default  # Self-hosted agent
```
- Pipeline runs on self-hosted Windows agent with WSL
- Agent provides Docker capabilities and security tools
- Bypasses Microsoft-hosted agent limitations

### 3. Security Scanning Stage
```yaml
- stage: BuildAndScan
  jobs:
  - job: BuildContainer
    steps:
    - checkout: self
    - script: |
        # Security scanning implementation
```

**Execution Flow**:
1. **Checkout**: Repository cloning with full history
2. **Infrastructure Scan**: TFSec analyzes Terraform files
3. **Secret Detection**: GitLeaks scans for exposed credentials
4. **Container Build**: Docker image creation with optimized layers
5. **Vulnerability Scan**: Trivy analyzes container for CVEs
6. **Report Generation**: SARIF output for security dashboards

### 4. Artifact Management
```yaml
- task: PublishTestResults@2
  inputs:
    testResultsFormat: 'VSTest'
    testResultsFiles: '**/*-results.sarif'
```
- Security scan results stored as pipeline artifacts
- Reports accessible through Azure DevOps interface
- Integration with external security tools via APIs

## 🔧 Self-Hosted Agent Architecture

### Windows Host with WSL
**Configuration**:
- Windows 11 with WSL2 Ubuntu distribution
- Docker Desktop with WSL integration
- Azure CLI and security tools installed

**Benefits**:
- No parallelism limitations
- Full control over agent environment
- Persistent tool installations
- Custom security tool configurations

### Agent Installation Process
```bash
# Download and configure Azure DevOps agent
mkdir c:\azagent
cd c:\azagent
# Extract agent package
.\config.cmd
# Configure with PAT token
.\run.cmd
```

## 🌐 Service Connection Architecture

### Azure Resource Manager Connection
- Uses workload identity federation for secure authentication
- Provides subscription-level access for resource management
- Eliminates need for long-lived service principal secrets

### Container Registry Connection
- Admin-enabled authentication for image push/pull operations
- Integrated with Azure RBAC for access control
- Supports geo-replication and cross-region access

### Kubernetes Connection
- Service account-based authentication to AKS cluster
- Namespace-level permissions for deployment operations
- Integration with Azure AD for developer access

## 📊 Monitoring and Observability

### Pipeline Metrics
- Build success/failure rates
- Security scan results and trends
- Deployment frequency and lead time
- Mean time to recovery (MTTR)

### Security Dashboards
- Vulnerability trends over time
- Secret detection alerts
- Compliance status reporting
- Risk assessment scoring

### Integration Points
- Azure Monitor for infrastructure metrics
- Log Analytics for centralized logging
- Application Insights for application performance
- Security Center for unified security management

## 🔄 Continuous Improvement

### Feedback Loops
- Security scan results inform development practices
- Pipeline metrics drive optimization efforts
- User feedback improves tool selection and configuration

### Automation Enhancements
- Automated dependency updates
- Self-healing pipeline configurations
- Dynamic security policy enforcement
- Intelligent test selection based on code changes