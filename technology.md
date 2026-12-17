# Technology Overview - Azure DevSecOps Pipeline

## Project Context

This document describes the technologies, architectural components, and security considerations associated with the Azure DevSecOps Pipeline proof of concept.

The project was developed in a personal lab environment. This document distinguishes between capabilities configured in the current pipeline, infrastructure defined through Terraform, and potential future enhancements.

## Architecture Components

### Azure DevOps

Azure DevOps provides tools for source control, software development lifecycle management, and CI/CD automation.

**Project Implementation:**

- YAML-based pipeline configuration.
- Automated pipeline triggers for the main branch.
- Self-hosted pipeline agent.
- Azure service connection authentication.
- Container image building and security scanning.
- Container image publishing to Azure Container Registry.

**Security Considerations:**

- Least-privilege service connections.
- Workload identity federation where supported.
- Branch protection and approval policies.
- Isolation and hardening of build agents.
- Protection of pipeline variables and credentials.

### Azure Container Registry (ACR)

Azure Container Registry provides a managed service for storing and distributing container images and other OCI artifacts.

**Project Implementation:**

- Terraform configuration defining an Azure Container Registry.
- Pipeline authentication to ACR using Azure CLI.
- Container image tagging and publishing.
- Build-specific and latest image tags.

**Security Considerations:**

- Disable administrator credentials when not required.
- Use appropriately scoped identity-based authentication.
- Restrict network access according to application requirements.
- Implement vulnerability assessment and image verification.
- Establish image retention and lifecycle policies.

The Terraform configuration currently allows public network access. Network restrictions remain an area for further security hardening.

### Azure Kubernetes Service (AKS)

Azure Kubernetes Service provides a managed Kubernetes control plane for orchestrating containerized workloads.

**Infrastructure Defined in Terraform:**

- Private AKS cluster.
- System and application node pools.
- Node pool autoscaling.
- User-assigned managed identity.
- Microsoft Entra ID and Azure RBAC integration.
- Azure networking and network policy configuration.
- Log Analytics integration.
- Key Vault Secrets Provider configuration.
- Microsoft Defender integration.

These capabilities are defined in the infrastructure configuration. Their presence in Terraform does not independently establish successful provisioning or operational validation.

**Current Limitation:**

The Azure DevOps pipeline publishes container images to ACR but does not contain an automated AKS deployment stage.

**Future Enhancements:**

- Automated Kubernetes application deployment.
- Deployment health checks.
- Progressive deployment strategies.
- Workload identity integration.
- Kubernetes admission control.
- Image signature verification.
- Workload-level network segmentation.

### Infrastructure as Code (Terraform)

Terraform provides declarative infrastructure provisioning using HashiCorp Configuration Language (HCL).

**Infrastructure Defined in the Repository:**

- Azure resource group.
- Azure Container Registry.
- Azure Kubernetes Service.
- Virtual network and subnet.
- Network security group.
- User-assigned managed identity.
- Azure role assignment.
- Azure Key Vault.
- Log Analytics workspace.

**Security Considerations:**

- Review infrastructure changes before applying them.
- Protect Terraform state and plan files.
- Maintain provider dependency versions.
- Restrict network exposure.
- Validate identity permissions.
- Separate reusable configuration from environment-specific values.
- Integrate automated infrastructure security scanning.

The current configuration uses local Terraform state unless a remote backend is separately configured.

## Security Scanning Technologies

### Trivy

Trivy provides vulnerability scanning for container images, filesystems, and other supported targets.

**Project Implementation:**

The current pipeline installs Trivy and scans the generated container image using:

```bash
trivy image --format table IMAGE_NAME:TAG
```

**Security Value:**

- Identifies known vulnerabilities in supported operating system packages and application dependencies.
- Provides vulnerability severity information.
- Supports investigation and remediation prioritization.

**Current Limitation:**

The pipeline does not configure an explicit vulnerability severity threshold or a nonzero exit code based on detected vulnerabilities.

**Future Enhancement:**

An example of a risk-based enforcement configuration is:

```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 IMAGE_NAME:TAG
```

This example is not currently implemented in the pipeline. Production thresholds should reflect documented organizational security policies and approved exceptions.

### Gitleaks

Gitleaks identifies potentially exposed secrets in source code and Git repositories using detection rules and pattern analysis.

**Project Implementation:**

The pipeline installs Gitleaks and executes a repository scan.

**Detection Capabilities:**

- API keys.
- Access tokens.
- Passwords.
- Private keys.
- Other supported credential patterns.

**Current Limitation:**

The existing pipeline uses shell error handling that allows execution to continue after a nonzero Gitleaks exit status.

This configuration demonstrates secret detection but does not establish an enforced security gate.

**Future Enhancements:**

- Enforce pipeline failure when prohibited secrets are detected.
- Distinguish scanner execution errors from security findings.
- Redact sensitive values from scan output.
- Establish an approved false-positive management process.
- Define credential revocation and rotation procedures for confirmed exposures.

### Terraform Security Scanning

Tools such as Checkov and TFSec can identify potential security misconfigurations within infrastructure-as-code definitions.

**Potential Security Checks:**

- Public network exposure.
- Excessive identity permissions.
- Missing encryption settings.
- Insecure storage configurations.
- Logging and monitoring configuration gaps.

An illustrative Checkov command is:

```bash
checkov -d infrastructure/
```

**Implementation Status:**

Automated Terraform security scanning is a proposed enhancement and is not configured in the current Azure DevOps pipeline.

## Current Pipeline Workflow

The current pipeline definition is available in [azure-pipelines.yml](pipelines/azure-pipelines.yml).

### 1. Pipeline Trigger

```yaml
trigger:
- main
```

Changes to the main branch trigger pipeline execution.

### 2. Build Agent Selection

```yaml
pool: Default
```

The pipeline uses the Default agent pool. The documented lab configuration uses a self-hosted agent running in a WSL environment.

### 3. Repository Checkout

The pipeline checks out the repository with full Git history.

### 4. Dockerfile Generation

The pipeline generates a sample Dockerfile using an NGINX Alpine base image.

The existing build configuration copies repository contents into the container image. Restricting the build context and explicitly selecting application files are identified security improvements.

### 5. Azure Container Registry Authentication

An Azure CLI pipeline task uses a configured Azure Resource Manager service connection to authenticate to ACR.

### 6. Container Image Build

Docker builds the sample container image using the generated Dockerfile.

### 7. Container Vulnerability Scanning

Trivy scans the generated container image and produces console output.

### 8. Secret Detection

Gitleaks scans the repository for potentially exposed credentials.

### 9. Container Image Publishing

The pipeline tags the container image and publishes it to Azure Container Registry.

Automated AKS deployment, image signing, structured security report publishing, and risk-based security gates are not implemented in the current pipeline.

## Self-Hosted Agent Architecture

### Windows Subsystem for Linux

The lab uses a self-hosted pipeline agent in a Windows and WSL environment.

**Technical Considerations:**

- Docker daemon availability.
- Azure CLI installation.
- Security scanning tool dependencies.
- Network connectivity to Azure services.
- Agent registration and authentication.

**Security Considerations:**

- Restrict access to the agent.
- Protect registration credentials.
- Maintain operating system and software patches.
- Limit access to the Docker daemon.
- Avoid exposing sensitive host files to pipeline workloads.
- Consider isolated or ephemeral build agents for production environments.

Self-hosted agents can address hosted-agent availability constraints but introduce additional maintenance, security, and operational responsibilities.

## Identity and Service Connection Architecture

### Azure Resource Manager Service Connection

The pipeline references an Azure Resource Manager service connection for Azure CLI authentication.

The service connection's authentication method and assigned permissions are managed outside the repository and cannot be independently verified from the pipeline YAML.

**Recommended Architecture:**

- Workload identity federation where supported.
- Least-privilege resource permissions.
- Appropriately scoped service connections.
- Restricted pipeline authorization.
- Periodic access reviews.

### Container Registry Authentication

The documented lab troubleshooting process included enabling ACR administrator access.

The current Terraform configuration specifies that administrator access is disabled.

This distinction reflects a lab troubleshooting workaround versus the intended infrastructure configuration.

Production implementations should prefer appropriately scoped Microsoft Entra identities and registry permissions.

### Kubernetes Identity

The Terraform configuration defines a user-assigned managed identity for AKS and an ACR pull role assignment.

The identity configuration requires further validation to ensure registry pull permissions are assigned to the appropriate kubelet identity.

Automated Kubernetes deployment authentication is not configured in the current pipeline.

## Monitoring and Observability

### Current Configuration

- Pipeline execution logs.
- Trivy console output.
- Gitleaks console output.
- Terraform definitions for Log Analytics and AKS monitoring integration.

### Potential Enhancements

- Structured security scan reporting.
- SARIF report generation and publication.
- Centralized vulnerability findings management.
- Security alerting and remediation tracking.
- Pipeline performance monitoring.
- Deployment success and failure tracking.
- Security control effectiveness measurement.

These enhancements represent potential monitoring capabilities rather than implemented dashboards or measured operational outcomes.

## Implementation Status

| Technology or Capability | Status |
|---|---|
| Azure DevOps pipeline | Configured |
| Self-hosted agent | Documented lab configuration |
| Docker image building | Configured |
| Trivy vulnerability scanning | Configured |
| Gitleaks secret detection | Configured |
| ACR image publishing | Configured |
| Terraform infrastructure | Defined in code |
| Private AKS cluster | Defined in Terraform |
| Key Vault integration | Defined in Terraform |
| Log Analytics integration | Defined in Terraform |
| Infrastructure security scanning | Future enhancement |
| Enforced security gates | Future enhancement |
| SARIF reporting | Future enhancement |
| Automated AKS application deployment | Future enhancement |
| Container image signing | Future enhancement |
| Centralized security dashboards | Future enhancement |

## Architecture Trade-offs

| Architecture Area | Current Approach | Recommended Evolution |
|---|---|---|
| Build agents | Self-hosted WSL environment | Isolated and hardened agents |
| Security scanning | Non-blocking scans | Risk-based enforcement |
| Container build context | Repository contents | Explicitly scoped application files |
| Registry networking | Public network access | Restricted access based on requirements |
| Terraform state | Local state by default | Protected remote state |
| Security reporting | Console output | Structured findings and evidence retention |
| Application delivery | Container image publishing | Validated and controlled AKS deployment |

## Supporting Documentation

- [Project Overview](README.md)
- [Lessons Learned](LessonsLearned.md)
- [Linux Commands Reference](LinuxCommands.md)
- [Pipeline Configuration](pipelines/azure-pipelines.yml)
- [Terraform Infrastructure](infrastructure/main.tf)
- [Resource Cleanup](teardown.md)

## Technology References

- [Azure DevOps](https://learn.microsoft.com/en-us/azure/devops/)
- [Azure Container Registry](https://learn.microsoft.com/en-us/azure/container-registry/)
- [Azure Kubernetes Service](https://learn.microsoft.com/en-us/azure/aks/)
- [Terraform](https://developer.hashicorp.com/terraform/docs)
- [Docker](https://docs.docker.com/)
- [Trivy](https://trivy.dev/)
- [Gitleaks](https://github.com/gitleaks/gitleaks)
- [Checkov](https://www.checkov.io/)

## Project Scope and Limitations

This document describes technologies explored through a personal DevSecOps lab and associated infrastructure configuration.

Configured capabilities are distinguished from proposed architectural enhancements. Infrastructure definitions do not independently establish successful deployment, operational validation, regulatory compliance, or production security effectiveness.
