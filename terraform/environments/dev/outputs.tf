output "deployment_region" {
  description = "Planned Azure deployment region"
  value       = var.location
}

output "environment" {
  description = "Configured environment"
  value       = var.environment
}

output "resource_group_name" {
  description = "Terraform-managed resource group name"
  value       = azurerm_resource_group.dev.name
}

output "resource_group_id" {
  description = "Terraform-managed resource group ID"
  value       = azurerm_resource_group.dev.id
}

output "vnet_ids" {
  description = "Virtual network IDs for hub and spoke networks"
  value = {
    hub     = module.hub_networking.vnet_id
    aro_hcp = module.aro_hcp_networking.vnet_id
    aks     = module.aks_networking.vnet_id
  }
}

output "subnet_ids" {
  description = "Subnet IDs grouped by network"
  value = merge(
    { for name, id in module.hub_networking.subnet_ids : "hub/${name}" => id },
    { for name, id in module.aro_hcp_networking.subnet_ids : "aro-hcp/${name}" => id },
    { for name, id in module.aks_networking.subnet_ids : "aks/${name}" => id }
  )
}

output "network_security_group_ids" {
  description = "Network security group IDs for the ARO HCP spoke"
  value = {
    for name, id in module.aro_hcp_networking.network_security_group_ids :
    "aro-hcp/${name}" => id
  }
}


output "cluster_resource_ids" {
  description = "Cluster IDs when the corresponding opt-in cluster flag is enabled"
  value = {
    aks     = try(module.aks_cluster[0].cluster_id, null)
    aro_hcp = try(module.aro_hcp_cluster[0].cluster_id, null)
  }
}
