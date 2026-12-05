
output "subscription_id" {
  description = "Azure subscription configured for this environment"
  value       = var.subscription_id
}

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

output "vnet_id" {
  description = "Virtual network ID"
  value       = module.networking.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to resource IDs"
  value       = module.networking.subnet_ids
}

output "network_security_group_ids" {
  description = "Map of NSG keys to resource IDs"
  value       = module.networking.network_security_group_ids
}
