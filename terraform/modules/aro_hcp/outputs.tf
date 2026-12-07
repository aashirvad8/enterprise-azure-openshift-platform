output "cluster_id" {
  description = "ARO HCP cluster resource ID"
  value       = azapi_resource.cluster.id
}

output "cluster_name" {
  description = "ARO HCP cluster name"
  value       = azapi_resource.cluster.name
}

output "node_pool_id" {
  description = "ARO HCP node pool resource ID"
  value       = azapi_resource.node_pool.id
}

output "operator_identity_ids" {
  description = "The 13 user-assigned managed identity resource IDs required by ARO HCP"
  value       = { for key, identity in azurerm_user_assigned_identity.operator : key => identity.id }
}

output "dns_base_domain" {
  description = "Service-reported DNS base domain for the ARO HCP cluster"
  value       = try(azapi_resource.cluster.output.dns_base_domain, null)
}

output "dns_base_domain_prefix" {
  description = "Service-reported DNS base domain prefix"
  value       = try(azapi_resource.cluster.output.dns_base_domain_prefix, null)
}

output "api_url" {
  description = "Service-reported ARO HCP API endpoint URL"
  value       = try(azapi_resource.cluster.output.api_url, null)
}

output "console_url" {
  description = "Service-reported ARO HCP console endpoint URL"
  value       = try(azapi_resource.cluster.output.console_url, null)
}