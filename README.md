# Azure DevSecOps Pipeline

## Project Overview

This proof of concept demonstrates the integration of automated security scanning into an Azure DevOps CI/CD pipeline. The project explores how security controls can be incorporated into the software development lifecycle to identify vulnerabilities and exposed secrets before applications are released.

The pipeline configuration includes container image building, vulnerability scanning, secret detection, and publishing container images to Azure Container Registry (ACR).

The project was developed in a personal lab environment to explore DevSecOps architecture, security automation, infrastructure as code, and cloud deployment considerations.

## Architecture Objectives

- Integrate security earlier in the software development lifecycle.
- Automate container vulnerability scanning and secret detection.
- Explore infrastructure provisioning using Terraform.
- Establish repeatable container build and publishing processes.
- Evaluate authentication and access requirements between Azure DevOps and Azure resources.
- Restrict container build contexts to intended application files.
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
| NGINX | Sample application web server |
| Trivy | Container vulnerability scanning |
| Gitleaks | Repository secret detection |
| Azure Container Registry | Container image storage |
| Azure Kubernetes Service | Intended container deployment platform |
| Windows Subsystem for Linux | Self-hosted pipeline agent environment |

## Architecture and Pipeline Workflow

The current pipeline configuration defines the following workflow:

1. A commit to the main branch triggers the Azure DevOps pipeline when automatic execution is enabled.
2. The self-hosted agent checks out the repository.
3. A sample HTML application and Dockerfile are generated within a dedicated application directory.
4. The pipeline authenticates to Azure Container Registry.
5. Docker builds the container image using the restricted application build context.
6. Trivy scans the container image for vulnerabilities.
7. Gitleaks scans the repository for potentially exposed secrets.
8. The container image is tagged and published to Azure Container Registry.

The pipeline definition is available in [azure-pipelines.yml](pipelines/azure-pipelines.yml).

## Security Controls and Implementation Status

| Security Capability | Status |
|---|---|
| Container vulnerability scanning | Configured |
| Repository secret detection | Configured |
| Azure service connection authentication | Configured |
| Container registry publishing | Configured |
| Restricted Docker build context | Configured; execution validation pending |
| Allowlist-based Docker build exclusions | Configured; execution validation pending |
| Explicit application file selection | Configured; execution validation pending |
| Version-specific Gitleaks download | Configured; execution validation pending |
| Gitleaks output redaction | Configured; execution validation pending |
| Infrastructure-as-code security scanning | Future enhancement |
| Risk-based pipeline blocking | Future enhancement |
| SARIF security reporting | Future enhancement |
| Container image signing | Future enhancement |
| Automated AKS deployment | Future enhancement |

Configuration status indicates that a capability is represented in the repository. It does not independently establish successful execution or operational effectiveness.

## Security Architecture Considerations

### Shift-Left Security

Integrating security scanning into the development lifecycle provides an opportunity to identify vulnerabilities and exposed credentials before applications reach deployment environments.

### Identity and Access Management

Azure DevOps service connections provide authentication to Azure resources.

Production implementations should consider:

- Least-privilege permissions.
- Appropriately scoped service connections.
- Workload identity federation where supported.
- Separation of infrastructure management and registry access permissions.
- Protection of pipeline credentials and sensitive variables.
- Periodic review of identity permissions.

### Security Detection and Enforcement

The current pipeline demonstrates security scanning in a non-blocking configuration.

Trivy does not enforce vulnerability-based pipeline failure thresholds. Gitleaks nonzero exit statuses are handled in a manner that allows pipeline execution to continue.

Consequently, the presence of security scanning does not guarantee that vulnerable images or images associated with exposed secrets are prevented from being published.

A production implementation should establish:

- Documented vulnerability severity thresholds.
- Enforced pipeline failure conditions.
- Distinction between scanner execution failures and security findings.
- Approved security exception procedures.
- Exception ownership and expiration.
- Remediation requirements before release.

### Container Build Context Security

The original lab configuration copied repository contents into the container image.

A subsequent security architecture review identified the potential for unintended inclusion of repository metadata, infrastructure configuration, and sensitive files.

The revised pipeline configuration addresses this concern through:

- A dedicated `sample-app` build directory.
- Explicit selection of the intended HTML application file.
- An allowlist-based `.dockerignore` configuration.
- Separation of application content from infrastructure and repository files.

The [Docker build context exclusion file](sample-app/.dockerignore) excludes files by default and permits only the intended application and build files.

The repository also uses a `.gitignore` file to reduce the risk of inadvertently committing sensitive configuration and generated artifacts.

Git exclusions and Docker build-context exclusions serve different purposes and should be treated as complementary controls.

These configuration improvements have not yet been validated through a subsequent pipeline execution.

### Software Supply Chain Security

Container vulnerability scanning provides visibility into known vulnerabilities within container images.

Additional security considerations include:

- Using trusted base images.
- Pinning approved image versions or digests.
- Selecting approved security scanning tool versions.
- Verifying downloaded artifacts using trusted checksums or signatures.
- Generating software bills of materials (SBOMs).
- Implementing container image signing and verification.
- Maintaining vulnerability databases.
- Protecting build environments and dependencies.

The revised pipeline uses a version-specific Gitleaks download URL and enables redaction of detected secret values.

The historical Trivy installation method remains in the pipeline and requires modernization before reuse.

### Infrastructure as Code Security

Terraform defines infrastructure components associated with the intended Azure deployment environment.

Security considerations include:

- Reviewing Terraform plans before applying changes.
- Protecting Terraform state and plan files.
- Maintaining provider dependency versions.
- Reviewing network exposure.
- Validating identity permissions.
- Separating environment-specific configuration from reusable infrastructure.
- Integrating automated infrastructure security scanning.

Terraform configuration alone does not establish that infrastructure has been successfully deployed or securely configured.

### Network Security

The Terraform configuration includes a virtual network, subnet, network security group, and private AKS cluster configuration.

Azure Container Registry currently permits public network access.

Production implementations should evaluate:

- Private connectivity requirements.
- Registry network access restrictions.
- Workload network segmentation.
- Ingress and egress controls.
- Network security group rules.
- Private endpoint and DNS requirements.

These configurations require environment-specific validation.

### Auditability

Pipeline execution logs and security scan output can support traceability.

A more mature implementation should consider:

- Structured security reporting.
- Centralized security findings management.
- Appropriate evidence retention.
- Traceability between code changes, builds, and published images.
- Protection of sensitive information contained in security reports.

Structured security reporting and centralized findings management remain future enhancements.

## Infrastructure Components

The Terraform configuration defines the following Azure resources:

- Resource group.
- Azure Container Registry.
- Azure Kubernetes Service.
- Virtual network and subnet.
- Network security group.
- User-assigned managed identity.
- Azure role assignment.
- Azure Key Vault.
- Log Analytics workspace.

The AKS configuration includes private cluster settings, node pools, autoscaling, Microsoft Entra ID integration, Azure RBAC, network policies, monitoring, Key Vault Secrets Provider integration, and Microsoft Defender configuration.

These capabilities are defined in Terraform and should not be interpreted as independently validated operational controls.

## Prerequisites

- Azure subscription with appropriate resource provisioning permissions.
- Azure DevOps organization.
- Configured Azure DevOps service connection.
- Self-hosted Linux or WSL pipeline agent.
- Terraform.
- Docker.
- Git.
- Azure CLI.

## Pre-Deployment Review

This repository contains historical lab configuration and subsequent security-focused revisions.

Before attempting to deploy the infrastructure or execute the pipeline:

- Review current Azure service and Kubernetes version requirements.
- Review Terraform provider compatibility.
- Supply appropriate environment-specific Microsoft Entra ID group identifiers.
- Validate managed identity and AKS registry access permissions.
- Review Key Vault network access and resource deletion settings.
- Update pipeline variables to match the target environment, including the actual Terraform-generated registry name.
- Review and modernize security tool installation methods.
- Verify security tool versions and artifact integrity.
- Validate Docker build-context restrictions.
- Review pipeline triggers and service connection permissions.
- Review anticipated Azure resource costs.
- Confirm that no credentials or sensitive configuration are present in the repository or build environment.

The revised configuration has not been independently deployment-tested. Automatic pipeline execution should remain disabled until the configuration has been reviewed and is ready for controlled testing.

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/komodt01/Azure-DevSecOps-Pipeline.git
cd Azure-DevSecOps-Pipeline
```

### 2. Review Infrastructure Configuration

```bash
cd infrastructure
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the proposed infrastructure changes, permissions, network configuration, and anticipated costs.

Only apply the configuration after completing the pre-deployment review and resolving any validation issues.

```bash
terraform apply
```

### 3. Configure Azure DevOps

- Configure the Azure service connection.
- Configure the self-hosted pipeline agent.
- Update pipeline variables to match the Azure environment.
- Import the pipeline definition from `pipelines/azure-pipelines.yml`.
- Review automatic trigger settings before enabling execution.

### 4. Execute and Validate the Pipeline

When the environment is ready for controlled testing:

- Trigger a pipeline execution.
- Review the sample application and Dockerfile generation.
- Verify that the Docker build context contains only intended files.
- Inspect the resulting container image for unintended repository content.
- Review Trivy and Gitleaks execution results.
- Confirm that sensitive values are appropriately redacted.
- Verify container image publishing to Azure Container Registry.
- Document execution failures, security findings, and remediation activities.

These steps represent recommended validation activities and do not indicate that the revised configuration has already passed testing.

## Lessons Learned

The project provided practical exposure to:

- Azure DevOps service connection configuration.
- Microsoft Entra ID authentication and permission considerations.
- Self-hosted pipeline agent configuration using WSL.
- Azure Container Registry authentication.
- YAML pipeline configuration and troubleshooting.
- Docker service management.
- Security scanning tool installation and integration.
- Differences between security detection and security enforcement.

The subsequent repository review also identified the importance of:

- Restricting container build contexts.
- Explicitly selecting application files.
- Using complementary Git and Docker exclusion controls.
- Avoiding inconsistent security tool download references.
- Redacting sensitive security scan output.
- Distinguishing configured security controls from validated security controls.
- Documenting implementation limitations accurately.

Additional details are available in [Lessons Learned](LessonsLearned.md).

## Future Enhancements

- Implement Terraform security scanning using Checkov or TFSec.
- Configure vulnerability severity thresholds and pipeline failure conditions.
- Implement enforced secret detection.
- Distinguish scanner execution failures from security findings.
- Implement an approved security exception process.
- Generate and retain structured security scan reports.
- Modernize security tool installation methods.
- Verify downloaded security tool artifacts.
- Pin approved container base image versions or digests.
- Generate software bills of materials.
- Integrate container image signing and verification.
- Implement automated AKS deployment and deployment validation.
- Strengthen registry network access controls.
- Validate AKS managed identity permissions.
- Implement protected remote Terraform state.
- Replace lab-specific authentication configurations with least-privilege, production-oriented identity patterns.
- Evaluate pipeline execution metrics and security control effectiveness through repeatable testing.

## Resource Cleanup

Azure resources may incur costs while provisioned.

Review the [Teardown Guide](teardown.md) after completing the lab to remove resources that are no longer required.

Confirm the active Azure subscription and project resource ownership before performing destructive operations.

## Supporting Documentation

| Document | Description |
|---|---|
| [Technology Overview](technology.md) | Architecture components and security technologies |
| [Linux Commands Reference](LinuxCommands.md) | Technical commands and troubleshooting references |
| [Lessons Learned](LessonsLearned.md) | Lab challenges and security architecture considerations |
| [Teardown Guide](teardown.md) | Resource cleanup and credential protection |
| [Pipeline Configuration](pipelines/azure-pipelines.yml) | Azure DevOps pipeline definition |
| [Terraform Configuration](infrastructure/main.tf) | Azure infrastructure definitions |
| [Docker Build Exclusions](sample-app/.dockerignore) | Allowlist-based Docker build context protection |

## External References

- [Azure DevOps Documentation](https://learn.microsoft.com/en-us/azure/devops/)
- [Azure Container Registry Documentation](https://learn.microsoft.com/en-us/azure/container-registry/)
- [Azure Kubernetes Service Documentation](https://learn.microsoft.com/en-us/azure/aks/)
- [Docker Build Context Documentation](https://docs.docker.com/build/concepts/context/)
- [Trivy Documentation](https://trivy.dev/)
- [Gitleaks](https://github.com/gitleaks/gitleaks)
- [Terraform Documentation](https://developer.hashicorp.com/terraform)
- [Kubernetes Security Documentation](https://kubernetes.io/docs/concepts/security/)

## Project Scope and Limitations

This repository represents a personal technical lab and architectural proof of concept. It is intended to demonstrate DevSecOps concepts, security architecture considerations, hands-on technical exploration, and iterative security improvements.

The repository distinguishes between historical lab activities, current configuration, subsequent security-focused revisions, and proposed future enhancements.

The revised pipeline and infrastructure configuration have not undergone a subsequent end-to-end deployment validation or comprehensive security assessment.

The project does not claim production deployment experience, measured reductions in security incidents, regulatory compliance certification, deployment-frequency improvements, or quantified operational cost savings.
