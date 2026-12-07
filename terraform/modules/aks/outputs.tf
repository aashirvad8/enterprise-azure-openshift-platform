output "cluster_id" {
  description = "AKS cluster resource ID"
  value       = azurerm_kubernetes_cluster.main.id
}

output "cluster_name" {
  description = "AKS cluster name"
  value       = azurerm_kubernetes_cluster.main.name
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for workload identity federation"
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}

output "cluster_identity_principal_id" {
  description = "Principal ID of the AKS user-assigned identity"
  value       = azurerm_user_assigned_identity.cluster.principal_id
}

output "private_fqdn" {
  description = "Private Kubernetes API FQDN"
  value       = azurerm_kubernetes_cluster.main.private_fqdn
}


output "user_node_pool_id" {
  description = "AKS user node pool resource ID"
  value       = azurerm_kubernetes_cluster_node_pool.user.id
}
