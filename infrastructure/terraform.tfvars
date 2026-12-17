
# terraform.tfvars
# Historical lab configuration.
# Review Kubernetes version and environment-specific
# settings before provisioning resources.

project_name        = "mydevsecops"
resource_group_name = "rg-mydevsecops"
location            = "East US"
kubernetes_version  = "1.30.6"
node_count          = 2
node_vm_size        = "Standard_D2s_v3"

allowed_cidr_blocks = [
  "10.0.0.0/8",
  "172.16.0.0/12",
  "192.168.0.0/16"
]

# Supply the appropriate Microsoft Entra ID group
# object IDs before deploying to a target environment.
aks_admin_group_object_ids = []

common_tags = {
  Environment = "dev"
  Project     = "DevSecOps"
  Owner       = "YourName"
  ManagedBy   = "Terraform"
}
