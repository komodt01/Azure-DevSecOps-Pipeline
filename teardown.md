# Teardown Guide - DevSecOps Pipeline Project

## 🚨 Important Notice

This guide will completely remove all Azure resources and configurations created during the DevSecOps pipeline project. **This action is irreversible** and will result in:
- Loss of all stored data
- Deletion of container images
- Removal of pipeline history
- Termination of running services

**Ensure you have backed up any important data before proceeding.**

## 💰 Cost Optimization Priority Order

Tear down resources in this order to minimize ongoing costs:

1. **Azure Kubernetes Service (AKS)** - Highest cost impact
2. **Azure Container Registry** - Storage and compute costs
3. **Virtual Machines/Compute** - Running compute costs
4. **Storage Accounts** - Data storage costs
5. **Networking Resources** - Minimal ongoing costs

---

## 🗂️ Phase 1: Azure DevOps Cleanup

### Stop Running Pipelines
```bash
# Navigate to Azure DevOps
# https://dev.azure.com/komodt/Azure-DevSecOps-Pipeline

# Cancel any running pipeline builds
# Pipelines → Azure-DevSecOps-Pipeline → Cancel running builds
```

### Remove Service Connections
1. **Go to Project Settings** → **Service connections**
2. **Delete each service connection**:
   - `azure-rm-connection`
   - `acr-service-connection` 
   - `AKS Connection - mydevsecops`
   - Any draft connections

### Self-Hosted Agent Cleanup
```bash
# Stop the running agent
# In your agent terminal window, press Ctrl+C

# Navigate to agent directory
cd /mnt/c/azagent

# Remove agent configuration
./config.cmd remove

# Optional: Remove agent directory
# rm -rf /mnt/c/azagent
```

### Azure DevOps Project (Optional)
```bash
# If you want to delete the entire project:
# Go to Project Settings → Overview → Delete Project
# Type project name to confirm deletion
```

---

## ☁️ Phase 2: Azure Resource Cleanup

### Method 1: Terraform Destroy (Recommended)
```bash
# Navigate to infrastructure directory
cd /mnt/c/Users/k_omo/Documents/GitHub_New/Azure-DevSecOps-Pipeline/infrastructure

# Login to Azure
az login

# Set correct subscription
az account set --subscription "7d939770-deef-433d-9283-5bd5eb79aeaf"

# Initialize Terraform
terraform init

# Review what will be destroyed
terraform plan -destroy

# Destroy all resources
terraform destroy

# Confirm destruction when prompted
# Type 'yes' to confirm
```

### Method 2: Manual Azure CLI Cleanup

#### Stop AKS Cluster (Immediate Cost Savings)
```bash
# Stop AKS cluster to halt compute costs
az aks stop --resource-group rg-mydevsecops --name mydevsecops-aks

# Verify cluster is stopped
az aks show --resource-group rg-mydevsecops --name mydevsecops-aks --query "powerState"
```

#### Delete AKS Cluster
```bash
# Delete the AKS cluster (highest cost item)
az aks delete --resource-group rg-mydevsecops --name mydevsecops-aks --yes --no-wait

# Monitor deletion progress
az aks show --resource-group rg-mydevsecops --name mydevsecops-aks
```

#### Delete Container Registries
```bash
# List all ACRs in resource group
az acr list --resource-group rg-mydevsecops --output table

# Delete ACRs
az acr delete --name mydevsecopsacr --resource-group rg-mydevsecops --yes
az acr delete --name mydevsecopsacrzchcr26 --resource-group rg-mydevsecops --yes
```

#### Delete Storage Accounts
```bash
# List storage accounts
az storage account list --resource-group rg-mydevsecops --output table

# Delete storage accounts
az storage account delete --name <storage-account-name> --resource-group rg-mydevsecops --yes
```

#### Delete Virtual Networks and Networking
```bash
# List virtual networks
az network vnet list --resource-group rg-mydevsecops --output table

# Delete virtual networks (this will delete associated subnets)
az network vnet delete --name mydevsecops-vnet --resource-group rg-mydevsecops

# Delete any remaining network security groups
az network nsg list --resource-group rg-mydevsecops --output table
az network nsg delete --name mydevsecops-nsg --resource-group rg-mydevsecops
```

#### Delete Public IPs and Load Balancers
```bash
# List public IPs
az network public-ip list --resource-group rg-mydevsecops --output table

# Delete public IPs
az network public-ip delete --name <public-ip-name> --resource-group rg-mydevsecops

# List load balancers
az network lb list --resource-group rg-mydevsecops --output table

# Delete load balancers
az network lb delete --name <load-balancer-name> --resource-group rg-mydevsecops
```

#### Final Resource Group Deletion
```bash
# List all remaining resources
az resource list --resource-group rg-mydevsecops --output table

# Delete the entire resource group (removes all remaining resources)
az group delete --name rg-mydevsecops --yes --no-wait

# Verify deletion
az group show --name rg-mydevsecops
```

### Method 3: Azure Portal Cleanup
1. **Go to Azure Portal** (https://portal.azure.com)
2. **Navigate to Resource Groups**
3. **Find `rg-mydevsecops`**
4. **Click Delete resource group**
5. **Type the resource group name to confirm**
6. **Click Delete**

---

## 💻 Phase 3: Local Environment Cleanup

### Docker Cleanup
```bash
# Remove project-related Docker images
docker images | grep devsecops
docker rmi $(docker images | grep devsecops | awk '{print $3}')

# Remove all unused Docker resources
docker system prune -a --volumes

# Confirm cleanup
docker images
docker ps -a
```

### Local File Cleanup
```bash
# Navigate to project directory
cd /mnt/c/Users/k_omo/Documents/GitHub_New/

# Optional: Remove local project files
# rm -rf Azure-DevSecOps-Pipeline

# Or keep for reference and remove sensitive files
cd Azure-DevSecOps-Pipeline
rm -f infrastructure/terraform.tfstate*
rm -f infrastructure/.terraform.lock.hcl
rm -rf infrastructure/.terraform/
```

### WSL and Tool Cleanup
```bash
# Remove installed security tools (optional)
sudo apt remove trivy -y
rm -f gitleaks
rm -f gitleaks.tar.gz

# Clean package cache
sudo apt autoremove -y
sudo apt autoclean
```

---

## 🔍 Phase 4: Verification and Monitoring

### Verify Azure Resource Deletion
```bash
# Check that resource group is deleted
az group list --output table | grep mydevsecops

# Check for any remaining resources
az resource list --output table | grep mydevsecops

# Check billing
az consumption usage list --output table
```

### Verify Azure DevOps Cleanup
1. **Check Pipelines**: Ensure no active builds
2. **Check Service Connections**: Verify all connections removed
3. **Check Agent Pools**: Confirm agent is offline/removed

### Monitor Costs
```bash
# Check Azure billing
az billing invoice list --output table

# Monitor usage
az consumption usage list --start-date 2025-07-18 --end-date 2025-07-19
```

---

## 📋 Cleanup Checklist

### Azure Resources
- [ ] AKS cluster stopped and deleted
- [ ] Container registries deleted
- [ ] Storage accounts removed
- [ ] Virtual networks deleted
- [ ] Public IPs and load balancers removed
- [ ] Resource group deleted
- [ ] No remaining billable resources

### Azure DevOps
- [ ] Pipeline builds stopped
- [ ] Service connections removed
- [ ] Self-hosted agent stopped and removed
- [ ] Project deleted (if desired)

### Local Environment
- [ ] Docker images cleaned up
- [ ] Terraform state files removed
- [ ] Local project files backed up or removed
- [ ] Security tools uninstalled (optional)

### Verification
- [ ] Azure portal shows no resources in subscription
- [ ] No unexpected charges in billing
- [ ] Azure DevOps shows no active services
- [ ] Local disk space reclaimed

---

## 🚨 Troubleshooting Common Issues

### Resource Deletion Failures
```bash
# Force delete stuck resources
az resource delete --ids <resource-id> --force

# Skip resource locks
az lock list --resource-group rg-mydevsecops
az lock delete --name <lock-name> --resource-group rg-mydevsecops
```

### Service Principal Cleanup
```bash
# List service principals created
az ad sp list --display-name "azure-devsecops-pipeline-sp" --output table

# Delete service principals
az ad sp delete --id <service-principal-id>
```

### Persistent Storage Issues
```bash
# Force delete storage accounts
az storage account delete --name <storage-name> --resource-group rg-mydevsecops --yes --force
```

---

## 💡 Post-Teardown Recommendations

### Cost Monitoring
- Set up Azure cost alerts for your subscription
- Review Azure Advisor recommendations
- Enable Azure Cost Management for future projects

### Knowledge Retention
- Save project documentation and lessons learned
- Export pipeline YAML for future reference
- Document any custom configurations or scripts

### Security Cleanup
- Revoke any personal access tokens created
- Remove stored credentials from local environment
- Update any shared service accounts or keys

---

## ⚠️ Final Warning

**Double-check your subscription** before running teardown commands. Ensure you're targeting the correct:
- Subscription ID: `7d939770-deef-433d-9283-5bd5eb79aeaf`
- Resource Group: `rg-mydevsecops`
- Azure DevOps Organization: `komodt`

**This teardown is irreversible. All data and configurations will be permanently lost.**

---

*Estimated teardown time: 15-30 minutes*  
*Estimated cost savings: $50-200/month depending on resource usage*