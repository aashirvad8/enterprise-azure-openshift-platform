locals {
  identity_names = {
    "cluster-api-azure"          = "${var.cluster_name}-cp-cluster-api-azure"
    "control-plane"              = "${var.cluster_name}-cp-control-plane"
    "cloud-controller-manager"   = "${var.cluster_name}-cp-cloud-controller-manager"
    ingress                      = "${var.cluster_name}-cp-ingress"
    "disk-csi-driver"            = "${var.cluster_name}-cp-disk-csi-driver"
    "file-csi-driver"            = "${var.cluster_name}-cp-file-csi-driver"
    "image-registry"             = "${var.cluster_name}-cp-image-registry"
    "cloud-network-config"       = "${var.cluster_name}-cp-cloud-network-config"
    kms                          = "${var.cluster_name}-cp-kms"
    "data-plane-disk-csi-driver" = "${var.cluster_name}-dp-disk-csi-driver"
    "data-plane-file-csi-driver" = "${var.cluster_name}-dp-file-csi-driver"
    "data-plane-image-registry"  = "${var.cluster_name}-dp-image-registry"
    "service-managed"            = "${var.cluster_name}-service-managed-identity"
  }

  role_ids = {
    reader                   = "acdd72a7-3385-48ef-bd42-f606fba81ae7"
    cluster_api_provider     = "88366f10-ed47-4cc0-9fab-c8a06148393e"
    control_plane_operator   = "fc0c873f-45e9-4d0d-a7d1-585aab30c6ed"
    cloud_controller_manager = "a1f96423-95ce-4224-ab27-4e3dc72facd4"
    ingress_operator         = "0336e1d3-7a87-462b-b6db-342b63f7802c"
    file_storage_operator    = "0d7aedc0-15fd-4a67-a412-efad370c947e"
    image_registry_operator  = "8b32b316-c2f5-4ddf-b05b-83dacd2d08b5"
    network_operator         = "be7a6435-15ae-4171-8f30-4a343eff9e8f"
    kms_crypto_user          = "12338af0-0e69-4776-bea7-57ae8d297424"
    federated_credentials    = "ef318e2a-8334-4a05-9e4a-295a196c6a6e"
    service_managed_identity = "c0ff367d-66d8-445e-917c-583feb0ef0d4"
  }

  role_assignments = concat(
    [
      {
        key          = "cluster-api-vnet"
        identity_key = "cluster-api-azure"
        role_id      = local.role_ids.cluster_api_provider
        scope        = var.vnet_id
      },
      {
        key          = "control-plane-worker-subnet"
        identity_key = "control-plane"
        role_id      = local.role_ids.control_plane_operator
        scope        = var.worker_subnet_id
      },
      {
        key          = "control-plane-nsg"
        identity_key = "control-plane"
        role_id      = local.role_ids.control_plane_operator
        scope        = var.network_security_group_id
      },
      {
        key          = "cloud-controller-vnet"
        identity_key = "cloud-controller-manager"
        role_id      = local.role_ids.cloud_controller_manager
        scope        = var.vnet_id
      },
      {
        key          = "cloud-controller-nsg"
        identity_key = "cloud-controller-manager"
        role_id      = local.role_ids.cloud_controller_manager
        scope        = var.network_security_group_id
      },
      {
        key          = "ingress-vnet"
        identity_key = "ingress"
        role_id      = local.role_ids.ingress_operator
        scope        = var.vnet_id
      },
      {
        key          = "file-storage-vnet"
        identity_key = "file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.vnet_id
      },
      {
        key          = "file-storage-nsg"
        identity_key = "file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.network_security_group_id
      },
      {
        key          = "image-registry-vnet"
        identity_key = "image-registry"
        role_id      = local.role_ids.image_registry_operator
        scope        = var.vnet_id
      },
      {
        key          = "network-operator-vnet"
        identity_key = "cloud-network-config"
        role_id      = local.role_ids.network_operator
        scope        = var.vnet_id
      },
      {
        key          = "kms-key-vault"
        identity_key = "kms"
        role_id      = local.role_ids.kms_crypto_user
        scope        = var.key_vault_id
      },
      {
        key          = "data-plane-file-storage-vnet"
        identity_key = "data-plane-file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.vnet_id
      },
      {
        key          = "data-plane-file-storage-nsg"
        identity_key = "data-plane-file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.network_security_group_id
      },
      {
        key          = "data-plane-image-registry-vnet"
        identity_key = "data-plane-image-registry"
        role_id      = local.role_ids.image_registry_operator
        scope        = var.vnet_id
      },
      {
        key          = "service-managed-vnet"
        identity_key = "service-managed"
        role_id      = local.role_ids.service_managed_identity
        scope        = var.vnet_id
      },
      {
        key          = "service-managed-worker-subnet"
        identity_key = "service-managed"
        role_id      = local.role_ids.service_managed_identity
        scope        = var.worker_subnet_id
      },
      {
        key          = "service-managed-integration-subnet"
        identity_key = "service-managed"
        role_id      = local.role_ids.service_managed_identity
        scope        = var.integration_subnet_id
      },
      {
        key          = "service-managed-nsg"
        identity_key = "service-managed"
        role_id      = local.role_ids.service_managed_identity
        scope        = var.network_security_group_id
      },
      {
        key          = "cluster-api-worker-subnet"
        identity_key = "cluster-api-azure"
        role_id      = local.role_ids.cluster_api_provider
        scope        = var.worker_subnet_id
      },
      {
        key          = "cloud-controller-worker-subnet"
        identity_key = "cloud-controller-manager"
        role_id      = local.role_ids.cloud_controller_manager
        scope        = var.worker_subnet_id
      },
      {
        key          = "ingress-worker-subnet"
        identity_key = "ingress"
        role_id      = local.role_ids.ingress_operator
        scope        = var.worker_subnet_id
      },
      {
        key          = "file-storage-worker-subnet"
        identity_key = "file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.worker_subnet_id
      },
      {
        key          = "network-operator-worker-subnet"
        identity_key = "cloud-network-config"
        role_id      = local.role_ids.network_operator
        scope        = var.worker_subnet_id
      },
      {
        key          = "data-plane-file-storage-worker-subnet"
        identity_key = "data-plane-file-csi-driver"
        role_id      = local.role_ids.file_storage_operator
        scope        = var.worker_subnet_id
      }
    ],
    [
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
        ] : {
        key          = "service-reader-${identity_key}"
        identity_key = "service-managed"
        role_id      = local.role_ids.reader
        scope        = azurerm_user_assigned_identity.operator[identity_key].id
      }
    ],
    [
      for identity_key in [
        "data-plane-disk-csi-driver",
        "data-plane-file-csi-driver",
        "data-plane-image-registry"
        ] : {
        key          = "service-federated-${identity_key}"
        identity_key = "service-managed"
        role_id      = local.role_ids.federated_credentials
        scope        = azurerm_user_assigned_identity.operator[identity_key].id
      }
    ]
  )

  control_plane_identity_ids = {
    "cluster-api-azure"        = azurerm_user_assigned_identity.operator["cluster-api-azure"].id
    "control-plane"            = azurerm_user_assigned_identity.operator["control-plane"].id
    "cloud-controller-manager" = azurerm_user_assigned_identity.operator["cloud-controller-manager"].id
    ingress                    = azurerm_user_assigned_identity.operator["ingress"].id
    "disk-csi-driver"          = azurerm_user_assigned_identity.operator["disk-csi-driver"].id
    "file-csi-driver"          = azurerm_user_assigned_identity.operator["file-csi-driver"].id
    "image-registry"           = azurerm_user_assigned_identity.operator["image-registry"].id
    "cloud-network-config"     = azurerm_user_assigned_identity.operator["cloud-network-config"].id
    kms                        = azurerm_user_assigned_identity.operator["kms"].id
  }

  data_plane_identity_ids = {
    "disk-csi-driver" = azurerm_user_assigned_identity.operator["data-plane-disk-csi-driver"].id
    "file-csi-driver" = azurerm_user_assigned_identity.operator["data-plane-file-csi-driver"].id
    "image-registry"  = azurerm_user_assigned_identity.operator["data-plane-image-registry"].id
  }
}

resource "azurerm_user_assigned_identity" "operator" {
  for_each = local.identity_names

  name                = each.value
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_role_assignment" "operator" {
  for_each = {
    for assignment in local.role_assignments :
    assignment.key => assignment
  }

  scope                            = each.value.scope
  role_definition_id               = "/subscriptions/${var.subscription_id}/providers/Microsoft.Authorization/roleDefinitions/${each.value.role_id}"
  principal_id                     = azurerm_user_assigned_identity.operator[each.value.identity_key].principal_id
  principal_type                   = "ServicePrincipal"
  skip_service_principal_aad_check = true
}

resource "azapi_resource" "cluster" {
  type      = "Microsoft.RedHatOpenShift/hcpOpenShiftClusters@2026-10-01"
  name      = var.cluster_name
  parent_id = var.resource_group_id
  location  = var.location
  tags      = var.tags
  response_export_values = {
    dns_base_domain        = "properties.dns.baseDomain"
    dns_base_domain_prefix = "properties.dns.baseDomainPrefix"
    api_url                = "properties.api.url"
    console_url            = "properties.console.url"
  }
  identity {
    type = "UserAssigned"
    identity_ids = concat(
      values(local.control_plane_identity_ids),
      [azurerm_user_assigned_identity.operator["service-managed"].id]
    )
  }

  body = {
    properties = {
      version = {
        id           = var.cluster_version
        channelGroup = "stable"
      }
      dns = {}
      network = {
        networkType = "OVNKubernetes"
        podCidr     = var.pod_cidr
        serviceCidr = var.service_cidr
        machineCidr = var.machine_cidr
        hostPrefix  = var.host_prefix
      }
      etcd = {
        dataEncryption = {
          keyManagementMode = "CustomerManaged"
          customerManaged = {
            encryptionType = "KMS"
            kms = {
              activeKey = {
                name    = var.key_name
                version = var.key_version
              }
              vaultName    = var.key_vault_name
              keyVaultType = "KeyVault"
              visibility   = var.key_vault_visibility
            }
          }
        }
      }
      api = {
        visibility = var.api_visibility
      }
      ingress = {
        type = var.ingress_visibility
      }
      cryptoRestrictions = var.crypto_restrictions
      clusterImageRegistry = {
        state = "Enabled"
      }
      platform = {
        managedResourceGroup    = "${var.cluster_name}-managed-rg"
        subnetId                = var.worker_subnet_id
        vnetIntegrationSubnetId = var.integration_subnet_id
        outboundType            = "LoadBalancer"
        networkSecurityGroupId  = var.network_security_group_id
        operatorsAuthentication = {
          userAssignedIdentities = {
            controlPlaneOperators  = local.control_plane_identity_ids
            dataPlaneOperators     = local.data_plane_identity_ids
            serviceManagedIdentity = azurerm_user_assigned_identity.operator["service-managed"].id
          }
        }
      }
    }
  }

  depends_on = [
    azurerm_role_assignment.operator
  ]
}

resource "azapi_resource" "node_pool" {
  type      = "Microsoft.RedHatOpenShift/hcpOpenShiftClusters/nodePools@2026-10-01"
  name      = var.node_pool_name
  parent_id = azapi_resource.cluster.id
  location  = var.location

  body = {
    properties = {
      version = {
        id           = var.node_pool_version
        channelGroup = "stable"
      }
      platform = {
        subnetId = var.worker_subnet_id
        vmSize   = var.node_vm_size
        osDisk = {
          sizeGiB                = 64
          diskStorageAccountType = "StandardSSD_LRS"
        }
      }
      replicas = var.node_replicas
    }
  }
}
