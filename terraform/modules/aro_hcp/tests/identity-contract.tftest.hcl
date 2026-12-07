mock_provider "azurerm" {}
mock_provider "azapi" {}

run "aro_hcp_creates_required_operator_identity_set" {
  command = plan

  variables {
    subscription_id           = "00000000-0000-0000-0000-000000000000"
    cluster_name              = "test-aro"
    location                  = "centralindia"
    resource_group_id         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg"
    resource_group_name       = "test-rg"
    worker_subnet_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.Network/virtualNetworks/test-vnet/subnets/worker"
    integration_subnet_id     = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.Network/virtualNetworks/test-vnet/subnets/integration"
    vnet_id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.Network/virtualNetworks/test-vnet"
    network_security_group_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.Network/networkSecurityGroups/test-nsg"
    key_vault_id              = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/test-rg/providers/Microsoft.KeyVault/vaults/test-kv"
    key_vault_name            = "test-kv"
    key_version               = "11111111111111111111111111111111"
    cluster_version           = "4.22"
    node_pool_version         = "4.22.1"
  }

  assert {
    condition     = length(azurerm_user_assigned_identity.operator) == 13
    error_message = "ARO HCP must have nine control-plane, three data-plane and one service-managed identity."
  }

  assert {
    condition     = length(azurerm_role_assignment.operator) >= 25
    error_message = "ARO HCP operator role assignments must be created before the cluster."
  }

  assert {
    condition     = length(azapi_resource.cluster.identity[0].identity_ids) == 10
    error_message = "Only the nine control-plane operator identities and service-managed identity should be attached to the cluster resource identity."
  }

  assert {
    condition     = azapi_resource.cluster.body.properties.api.visibility == "Private"
    error_message = "ARO HCP API visibility should default to Private."
  }
  assert {
    condition = alltrue([
      for key in [
        "cluster-api-worker-subnet",
        "cloud-controller-worker-subnet",
        "ingress-worker-subnet",
        "file-storage-worker-subnet",
        "network-operator-worker-subnet",
        "data-plane-file-storage-worker-subnet"
      ] :
      contains(keys(azurerm_role_assignment.operator), key) &&
      azurerm_role_assignment.operator[key].scope == var.worker_subnet_id
    ])
    error_message = "All six required ARO HCP operator identities must have their required worker subnet role assignments."
  }

  assert {
    condition = alltrue([
      for key in [
        "cluster-api-vnet",
        "cloud-controller-vnet",
        "ingress-vnet",
        "file-storage-vnet",
        "image-registry-vnet",
        "network-operator-vnet",
        "data-plane-file-storage-vnet",
        "data-plane-image-registry-vnet",
        "service-managed-vnet"
      ] :
      contains(keys(azurerm_role_assignment.operator), key) &&
      azurerm_role_assignment.operator[key].scope == var.vnet_id
    ])
    error_message = "Required ARO HCP VNet role assignments must exist at the VNet scope."
  }

  assert {
    condition = alltrue([
      for key in [
        "control-plane-nsg",
        "cloud-controller-nsg",
        "file-storage-nsg",
        "data-plane-file-storage-nsg",
        "service-managed-nsg"
      ] :
      contains(keys(azurerm_role_assignment.operator), key) &&
      azurerm_role_assignment.operator[key].scope == var.network_security_group_id
    ])
    error_message = "Required ARO HCP NSG role assignments must exist at the NSG scope."
  }

  assert {
    condition = alltrue([
      for identity_key in [
        "cluster-api-azure",
        "control-plane",
        "cloud-controller-manager",
        "ingress",
        "disk-csi-driver",
        "file-csi-driver",
        "image-registry",
        "cloud-network-config",
        "kms"
      ] :
      contains(
        keys(azurerm_role_assignment.operator),
        "service-reader-${identity_key}"
      )
    ])
    error_message = "Service-managed identity must have Reader assignments for all nine control-plane identities."
  }

  assert {
    condition = alltrue([
      for identity_key in [
        "data-plane-disk-csi-driver",
        "data-plane-file-csi-driver",
        "data-plane-image-registry"
      ] :
      contains(
        keys(azurerm_role_assignment.operator),
        "service-federated-${identity_key}"
      )
    ])
    error_message = "Service-managed identity must have Federated Credentials assignments for all three data-plane identities."
  }

  assert {
    condition     = length(azurerm_role_assignment.operator) == 36
    error_message = "ARO HCP must have exactly 36 required operator role assignments."
  }
}
