# Both cluster modules are deliberately disabled by default.
# A normal dev plan therefore contains only the networking foundation.
# Enable a cluster only after quota, version, private connectivity, identity,
# permissions and cost preflight have been completed and separately approved.

module "aks_cluster" {
  count  = var.enable_aks_cluster ? 1 : 0
  source = "../../modules/aks"

  name                = "yotest-aks-dev"
  location            = var.location
  resource_group_name = azurerm_resource_group.dev.name
  node_subnet_id      = module.aks_networking.subnet_ids["aks-nodes"]

  admin_group_object_ids = var.aks_admin_group_object_ids
  kubernetes_version     = var.aks_kubernetes_version
  system_node_count      = var.aks_system_node_count

  tags = local.common_tags
}

module "aro_hcp_cluster" {
  count  = var.enable_aro_hcp_cluster ? 1 : 0
  source = "../../modules/aro_hcp"

  subscription_id           = var.subscription_id
  cluster_name              = "yotest-aro-hcp-dev"
  location                  = var.location
  resource_group_id         = azurerm_resource_group.dev.id
  resource_group_name       = azurerm_resource_group.dev.name
  vnet_id                   = module.aro_hcp_networking.vnet_id
  worker_subnet_id          = module.aro_hcp_networking.subnet_ids["aro-worker"]
  integration_subnet_id     = module.aro_hcp_networking.subnet_ids["aro-hcp-integration"]
  network_security_group_id = module.aro_hcp_networking.network_security_group_ids["aro-hcp"]

  key_vault_id         = var.aro_hcp_key_vault_id
  key_vault_name       = var.aro_hcp_key_vault_name
  key_name             = var.aro_hcp_key_name
  key_version          = var.aro_hcp_key_version
  key_vault_visibility = var.aro_hcp_key_vault_visibility

  cluster_version   = var.aro_hcp_cluster_version
  node_pool_version = var.aro_hcp_node_pool_version

  tags = local.common_tags
}
