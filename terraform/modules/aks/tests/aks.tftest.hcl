mock_provider "azurerm" {}

run "aks_uses_private_cilium_overlay_and_workload_identity" {
  command = plan

  variables {
    name                = "test-aks"
    location            = "centralindia"
    resource_group_name = "test-rg"
    node_subnet_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.Network/virtualNetworks/test-vnet/subnets/aks"
    admin_group_object_ids = [
      "00000000-0000-0000-0000-000000000001"
    ]
  }

  assert {
    condition     = azurerm_kubernetes_cluster.main.private_cluster_enabled
    error_message = "AKS must use a private API endpoint by default."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.main.network_profile[0].network_plugin_mode == "overlay" &&
      azurerm_kubernetes_cluster.main.network_profile[0].network_data_plane == "cilium"
    )
    error_message = "AKS must use Azure CNI Overlay with the Cilium data plane."
  }

  assert {
    condition     = azurerm_kubernetes_cluster_node_pool.user.mode == "User"
    error_message = "Application workloads must run on a separate user node pool."
  }

  assert {
    condition = (
      azurerm_kubernetes_cluster.main.oidc_issuer_enabled &&
      azurerm_kubernetes_cluster.main.workload_identity_enabled &&
      azurerm_kubernetes_cluster.main.local_account_disabled
    )
    error_message = "AKS must enable OIDC, Workload Identity and disable local accounts."
  }
}
