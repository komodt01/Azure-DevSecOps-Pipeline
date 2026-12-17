# Azure DevSecOps Pipeline

## Project Overview

This proof of concept demonstrates the integration of automated security scanning into an Azure DevOps CI/CD pipeline. The project explores how security controls can be incorporated into the software development lifecycle to identify vulnerabilities and exposed secrets before applications are released.

The implementation includes container image building, vulnerability scanning, secret detection, and publishing container images to Azure Container Registry (ACR).

The project was developed in a personal lab environment to explore DevSecOps architecture, security automation, infrastructure as code, and cloud deployment considerations.

## Architecture Objectives

- Integrate security earlier in the software development lifecycle.
- Automate container vulnerability scanning and secret detection.
- Explore infrastructure provisioning using Terraform.
- Establish repeatable container build and publishing processes.
- Evaluate authentication and access requirements between Azure DevOps and Azure resources.
- Identify opportunities for implementing risk-based security enforcement.

## Business Use Cases

The following scenarios illustrate potential enterprise applications of the architectural patterns explored in this project. They do not represent actual customer implementations or measured production outcomes.

### 1. Enterprise Software Development

- **Challenge:** Manual security reviews can introduce delays and inconsistent validation.
- **Architectural Approach:** Integrate automated security scanning into CI/CD workflows.
- **Potential Value:** Earlier vulnerability identification and more consistent security validation.

### 2. Financial Services

- **Challenge:** Organizations require security controls, traceability, and evidence to support regulatory obligations.
- **Architectural Approach:** Integrate security scanning and pipeline execution records into the software delivery process.
- **Potential Value:** Improved visibility into security findings and support for audit evidence collection.

### 3. Healthcare Data Protection

- **Challenge:** Applications processing sensitive healthcare information require appropriate security controls.
- **Architectural Approach:** Incorporate secret detection and container vulnerability scanning into development workflows.
- **Potential Value:** Reduced risk of introducing exposed credentials and known vulnerabilities.

These controls support broader security objectives but do not independently establish HIPAA compliance.

### 4. E-commerce Platform Security

- **Challenge:** Frequent application releases can introduce security risks.
- **Architectural Approach:** Incorporate repeatable security validation into automated build workflows.
- **Potential Value:** More consistent security assessments across application releases.

### 5. Organizations with Limited Security Resources

- **Challenge:** Smaller organizations may have limited resources for manual security assessments.
- **Architectural Approach:** Integrate automated security tools into existing development processes.
- **Potential Value:** Improved visibility into security findings and reduced reliance on repetitive manual checks.

## Technical Implementation

| Component | Purpose |
|---|---|
| Azure DevOps | CI/CD pipeline orchestration |
| Terraform | Infrastructure-as-code provisioning |
| Docker | Container image building |
| Trivy | Container vulnerability scanning |
| Gitleaks | Repository secret detection |
| Azure Container Registry | Container image storage |
| Azure Kubernetes Service | Intended container deployment platform |
| Windows Subsystem for Linux | Self-hosted pipeline agent environment |

## Architecture and Pipeline Workflow

The current pipeline configuration defines the following workflow:

1. A commit to the main branch triggers the Azure DevOps pipeline.
2. The self-hosted agent checks out the repository.
3. A sample Dockerfile is generated.
4. The pipeline authenticates to Azure Container Registry.
5. Docker builds the container image.
6. Trivy scans the container image for vulnerabilities.
7. Gitleaks scans the repository for exposed secrets.
8. The container image is tagged and published to Azure Container Registry.

## Security Controls and Implementation Status

| Security Capability | Status |
|---|---|
| Container vulnerability scanning | Configured |
| Repository secret detection | Configured |
| Azure service connection authentication | Configured |
| Container registry publishing | Configured |
| Infrastructure-as-code security scanning | Future enhancement |
| Risk-based deployment blocking | Future enhancement |
| SARIF security reporting | Future enhancement |
| Container image signing | Future enhancement |
| Automated AKS deployment | Future enhancement |

## Security Architecture Considerations

### Shift-Left Security

Integrating security scanning into the development lifecycle provides an opportunity to identify vulnerabilities and exposed credentials before applications reach deployment environments.

### Identity and Access Management

Azure DevOps service connections provide authentication to Azure resources. Production implementations should use least-privilege access, appropriately scoped identities, and workload identity federation where supported.

### Security Enforcement

The current pipeline demonstrates security scanning in a non-blocking configuration. It does not enforce vulnerability severity thresholds or consistently prevent builds from continuing when security findings are detected.

A production implementation should establish documented risk thresholds, enforce appropriate build failures, and provide an approved exception process.

### Supply Chain Security

Container scanning provides visibility into known vulnerabilities within container images. Additional controls, including image signing, trusted base images, dependency management, and software bills of materials (SBOMs), should be considered for production environments.

### Auditability

Pipeline execution logs and security scan output can support traceability. Centralized reporting, evidence retention, and security monitoring would require additional configuration.

## Prerequisites

- Azure subscription with appropriate resource provisioning permissions.
- Azure DevOps organization.
- Configured Azure DevOps service connection.
- Self-hosted Linux or WSL pipeline agent.
- Terraform.
- Docker.
- Git.
- Azure CLI.

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/komodt01/Azure-DevSecOps-Pipeline.git
cd Azure-DevSecOps-Pipeline
```

### 2. Review and Provision Infrastructure

Review the Terraform configuration, variables, permissions, and anticipated Azure costs before provisioning resources.

```bash
cd infrastructure
terraform init
terraform plan
terraform apply
```

### 3. Configure Azure DevOps

- Configure the Azure service connection.
- Configure the self-hosted pipeline agent.
- Update pipeline variables to match the Azure environment.
- Import the pipeline definition from `pipelines/azure-pipelines.yml`.

### 4. Execute and Review the Pipeline

- Trigger the pipeline through a commit or manual execution.
- Review the container build output.
- Review Trivy and Gitleaks scan results.
- Verify container image publishing to Azure Container Registry.

## Lessons Learned

The project provided practical exposure to:

- Azure DevOps service connection configuration.
- Entra ID authentication and permission considerations.
- Self-hosted pipeline agent configuration using WSL.
- Azure Container Registry authentication.
- YAML pipeline configuration and troubleshooting.
- Docker service management.
- Security scanning tool installation and integration.
- Differences between security detection and security enforcement.

Additional details are available in [Lessons Learned](LessonsLearned.md).

## Future Enhancements

- Implement Terraform security scanning using Checkov or TFSec.
- Configure vulnerability severity thresholds and pipeline failure conditions.
- Implement an approved security exception process.
- Generate and retain structured security scan reports.
- Integrate container image signing and verification.
- Implement automated AKS deployment and deployment validation.
- Replace lab-specific authentication configurations with least-privilege, production-oriented identity patterns.
- Evaluate pipeline execution metrics and security control effectiveness through repeatable testing.

## Resource Cleanup

Azure resources may incur costs while provisioned. Review the [Teardown Guide](teardown.md) after completing the lab to remove resources that are no longer required.

## Supporting Documentation

- [Technology Overview](technology.md)
- [Linux Commands Reference](LinuxCommands.md)
- [Lessons Learned](LessonsLearned.md)
- [Teardown Guide](teardown.md)
- [Azure DevOps Documentation](https://learn.microsoft.com/en-us/azure/devops/)
- [Kubernetes Security Documentation](https://kubernetes.io/docs/concepts/security/)

## Project Scope and Limitations

This repository represents a personal technical lab and architectural proof of concept. It is intended to demonstrate DevSecOps concepts, security architecture considerations, and hands-on technical exploration.

The project does not claim production deployment experience, measured reductions in security incidents, regulatory compliance certification, deployment-frequency improvements, or quantified operational cost savings.

## License

This project is licensed under the [MIT License](infrastructure/LICENSE).
