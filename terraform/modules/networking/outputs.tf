output "vnet_id" {
  description = "Virtual network resource ID"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Virtual network name"
  value       = azurerm_virtual_network.main.name
}

output "subnet_ids" {
  description = "Map of all subnet names to resource IDs, including delegated subnets"
  value       = local.subnet_ids
}

output "network_security_group_ids" {
  description = "Map of NSG keys to resource IDs"
  value       = { for name, nsg in azurerm_network_security_group.main : name => nsg.id }
}
