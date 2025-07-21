# terraform.tfvars
project_name         = "mydevsecops"
resource_group_name  = "rg-mydevsecops"
location            = "East US"
kubernetes_version  = "1.30.6"  # Updated to supported version
node_count          = 2
node_vm_size        = "Standard_D2s_v3"

allowed_cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]

aks_admin_group_object_ids = ["9a9ddd8e-4f8c-4d25-8186-1ecc6429a424"]

common_tags = {
  Environment = "dev"
  Project     = "DevSecOps"
  Owner       = "YourName"
  ManagedBy   = "Terraform"
}
