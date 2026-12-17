# Resource Teardown Guide - Azure DevSecOps Pipeline

## Purpose

This guide provides a structured approach to removing resources associated with the Azure DevSecOps Pipeline personal lab.

The objectives are to:

- Prevent unnecessary cloud resource charges.
- Remove infrastructure that is no longer required.
- Revoke unused credentials and permissions.
- Preserve project documentation and reusable configurations.
- Verify that project-related resources have been removed.

## Important Precautions

Resource deletion may be irreversible.

Before beginning:

- Confirm the active Azure subscription.
- Identify resources associated with this project.
- Confirm that resources are not shared with other applications or environments.
- Back up any required data and configuration.
- Preserve Terraform state until infrastructure deletion has been verified.
- Review the impact of each destructive command before execution.

The commands in this guide are reference procedures. Environment-specific values must be supplied before execution.

## Phase 1: Azure Environment Verification

### Verify the Active Subscription

```bash
az account show --output table
```

List available subscriptions:

```bash
az account list --output table
```

If necessary, select the appropriate subscription:

```bash
az account set --subscription "<subscription-id>"
```

### Identify Project Resources

```bash
az group list --output table
```

Set the project resource group:

```bash
RESOURCE_GROUP="rg-mydevsecops"
```

Review resources within the group:

```bash
az resource list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Confirm that the resource group contains only resources intended for removal.

## Phase 2: Azure DevOps Cleanup

### Disable Pipeline Execution

Within Azure DevOps:

1. Identify the project pipeline.
2. Disable automatic pipeline execution.
3. Cancel or allow active builds to complete as appropriate.
4. Confirm that no scheduled or queued executions remain.

### Review Service Connections

Navigate to Project Settings and Service Connections.

- Identify service connections created specifically for the lab.
- Review dependencies before removing them.
- Remove unused project-specific service connections.
- Review associated Microsoft Entra identities and role assignments.

Deleting a service connection does not necessarily remove all associated identity resources or permissions.

### Remove the Self-Hosted Agent

If the agent is no longer required:

1. Stop the agent using the appropriate service or process management commands.
2. Remove the agent registration using the Azure DevOps agent configuration utility.
3. Verify that the agent has been removed from its agent pool.
4. Remove local agent files only after confirming they are no longer required.

Do not remove agents or agent pools shared with other projects.

## Phase 3: Azure Infrastructure Cleanup

### Preferred Method: Terraform

Terraform should be the preferred cleanup method for infrastructure originally managed through Terraform.

Navigate to the repository infrastructure directory:

```bash
cd infrastructure/
```

Confirm the Terraform workspace:

```bash
terraform workspace show
```

Review resources recorded in Terraform state:

```bash
terraform state list
```

Generate a destruction plan:

```bash
terraform plan -destroy
```

Review the plan carefully and confirm that only intended resources will be removed.

Execute the destruction:

```bash
terraform destroy
```

Review the confirmation prompt before proceeding.

After execution, verify the remaining Terraform state:

```bash
terraform state list
```

If Terraform reports errors, investigate the remaining resources before removing or modifying state files.

### Alternative Method: Azure CLI

Manual cleanup may be necessary when Terraform cannot complete resource removal.

Manual deletion can create differences between Terraform state and actual Azure resources. Review and reconcile those differences before attempting subsequent Terraform operations.

#### Azure Kubernetes Service

List project AKS clusters:

```bash
az aks list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Delete the identified lab cluster:

```bash
az aks delete \
  --resource-group "$RESOURCE_GROUP" \
  --name "<aks-cluster-name>"
```

Verify that the cluster and associated resources have been removed.

Stopping an AKS cluster may reduce compute charges, but it does not necessarily eliminate all associated costs.

#### Azure Container Registry

List project registries:

```bash
az acr list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Delete the identified lab registry:

```bash
az acr delete \
  --resource-group "$RESOURCE_GROUP" \
  --name "<registry-name>"
```

Confirm that any required container images have been preserved before deletion.

#### Azure Key Vault

List project Key Vault resources:

```bash
az keyvault list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Review Key Vault retention, soft-delete, and purge-protection settings before removal.

A deleted Key Vault may remain recoverable during its configured retention period. Purge protection prevents permanent deletion before that period expires.

Do not attempt to bypass configured retention or purge-protection controls.

#### Networking and Supporting Resources

Review remaining project resources:

```bash
az resource list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Potential supporting resources include:

- Virtual networks and subnets.
- Network security groups.
- Public IP addresses.
- Load balancers.
- Managed disks.
- Log Analytics workspaces.
- Managed identities.

Confirm ownership and dependencies before deleting individual resources.

### Resource Group Deletion

If the resource group is dedicated exclusively to this lab, deleting the group may be an appropriate alternative to individual resource deletion.

First review its contents:

```bash
az resource list \
  --resource-group "$RESOURCE_GROUP" \
  --output table
```

Delete the resource group only after confirming that all contained resources are intended for removal:

```bash
az group delete --name "$RESOURCE_GROUP"
```

Verify deletion:

```bash
az group exists --name "$RESOURCE_GROUP"
```

An expected result following successful deletion is:

```text
false
```

Review any associated AKS-managed resource groups and resources outside the primary project resource group.

## Phase 4: Identity and Credential Cleanup

Review identities and credentials created specifically for the lab.

Potential cleanup activities include:

- Removing unused Azure role assignments.
- Removing unused service principals or application registrations.
- Revoking project-specific personal access tokens.
- Removing unused service connections.
- Removing stored registry credentials.

Before deleting an identity, confirm that it is not used by another application, service, or environment.

Log out of the project container registry when appropriate:

```bash
docker logout "<registry-name>.azurecr.io"
```

If Azure CLI authentication is no longer required:

```bash
az logout
```

These commands may affect the current local authentication session.

## Phase 5: Local Environment Cleanup

### Docker Images and Containers

Review existing containers and images:

```bash
docker ps -a
docker images
```

Stop a project-specific container:

```bash
docker stop "<container-id>"
```

Remove the identified container:

```bash
docker rm "<container-id>"
```

Remove a project-specific image:

```bash
docker rmi "<image-name>:<tag>"
```

Avoid unrestricted Docker pruning commands on systems used for multiple projects.

Docker volumes may contain persistent application data and should not be removed without reviewing their contents and ownership.

### Terraform Working Files

After confirming that infrastructure destruction is complete:

- Preserve Terraform configuration files.
- Preserve `.terraform.lock.hcl` for dependency reproducibility.
- Protect any retained Terraform state and backup files.
- Remove obsolete local plan files securely.
- Remove the local `.terraform/` working directory if no longer required.

Terraform state may contain sensitive information even when outputs are marked as sensitive.

Do not commit Terraform state or plan files to a public repository.

### Security Tools

Trivy, Gitleaks, Terraform, Docker, and Azure CLI may be useful for other projects.

Uninstall these tools only if they are no longer required.

## Phase 6: Verification and Cost Monitoring

### Verify Azure Resource Removal

```bash
az group exists --name "$RESOURCE_GROUP"
```

Review remaining resources:

```bash
az resource list --output table
```

Confirm that no unintended project-related resources remain.

Pay particular attention to:

- AKS-managed resource groups.
- Managed disks.
- Public IP addresses.
- Container registries.
- Log Analytics workspaces.
- Resources provisioned outside the primary resource group.

### Verify Azure DevOps Cleanup

Confirm that:

- Project pipeline execution has stopped.
- Unused service connections have been removed.
- Unused self-hosted agents have been removed.
- Project-specific credentials have been revoked.

### Review Azure Costs

Use Azure Cost Management and Billing to review project-related charges.

Billing information may not update immediately after resource deletion.

Resource removal should be verified independently of billing reports.

No specific cost savings are claimed because actual charges depend on resource configuration, usage, region, and pricing.

## Teardown Checklist

### Azure Infrastructure

- [ ] Correct subscription verified.
- [ ] Project resource ownership confirmed.
- [ ] Terraform destruction plan reviewed.
- [ ] Project infrastructure removed.
- [ ] Associated AKS-managed resources reviewed.
- [ ] Remaining project-related resources investigated.
- [ ] Key Vault retention requirements reviewed.

### Azure DevOps

- [ ] Pipeline execution disabled.
- [ ] Active or queued builds reviewed.
- [ ] Unused service connections removed.
- [ ] Unused self-hosted agents removed.

### Identity and Access Management

- [ ] Unused role assignments reviewed.
- [ ] Project-specific identities reviewed.
- [ ] Unused personal access tokens revoked.
- [ ] Stored registry credentials removed where appropriate.

### Local Environment

- [ ] Project-specific containers and images reviewed.
- [ ] Required project files preserved.
- [ ] Terraform state protected.
- [ ] Terraform dependency lock file preserved.
- [ ] Unused local artifacts removed.

### Final Verification

- [ ] Project-related cloud resources reviewed.
- [ ] Azure Cost Management reviewed.
- [ ] No unintended resource deletions identified.
- [ ] Project documentation retained.

## Troubleshooting

If resource deletion fails:

- Review the Azure error message.
- Check resource dependencies.
- Review resource locks and applicable policies.
- Confirm that the current identity has appropriate permissions.
- Review Terraform state consistency.
- Investigate service-specific deletion and retention requirements.

Resource locks and security policies should not be removed without understanding their purpose and obtaining appropriate authorization.

## Project Documentation

- [Project Overview](README.md)
- [Lessons Learned](LessonsLearned.md)
- [Technology Overview](technology.md)
- [Linux Commands Reference](LinuxCommands.md)

## References

- [Terraform Destroy](https://developer.hashicorp.com/terraform/cli/commands/destroy)
- [Azure Resource Group Management](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/manage-resource-groups-cli)
- [Azure Cost Management](https://learn.microsoft.com/en-us/azure/cost-management-billing/)
- [Azure Key Vault Soft Delete](https://learn.microsoft.com/en-us/azure/key-vault/general/soft-delete-overview)

## Scope and Limitations

This guide documents recommended cleanup procedures for the personal Azure DevSecOps lab. It does not represent a validated enterprise decommissioning process or confirmation that every listed cleanup procedure was executed.

Review current service requirements and environment-specific dependencies before executing destructive commands.
