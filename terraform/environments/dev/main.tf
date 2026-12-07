terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azapi" {}

locals {
  common_tags = {
    project     = "enterprise-azure-openshift-platform"
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

module "hub_networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location
  vnet_name           = "yotest-hub-vnet"
  address_space       = ["10.40.0.0/20"]

  subnets = {
    shared-services = {
      address_prefixes = ["10.40.0.0/24"]
    }

    GatewaySubnet = {
      address_prefixes = ["10.40.1.0/27"]
    }

    dns-inbound = {
      address_prefixes = ["10.40.2.0/28"]

      delegation = {
        name         = "dns-inbound-delegation"
        service_name = "Microsoft.Network/dnsResolvers"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  }

  network_security_groups = {}
  tags                    = local.common_tags
}

module "aro_hcp_networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location
  vnet_name           = "yotest-aro-hcp-vnet"
  address_space       = ["10.40.16.0/20"]

  subnets = {
    aro-worker = {
      address_prefixes = ["10.40.16.0/23"]
    }

    aro-hcp-integration = {
      address_prefixes = ["10.40.18.0/28"]
      delegation = {
        name         = "aro-hcp-delegation"
        service_name = "Microsoft.RedHatOpenShift/hcpOpenShiftClusters"
      }
    }
  }

  network_security_groups = {
    aro-hcp = {
      subnet_names = ["aro-worker", "aro-hcp-integration"]
      rules = {
        AllowWorkerToHcp443 = {
          priority                   = 100
          direction                  = "Outbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "443"
          source_address_prefix      = "10.40.16.0/23"
          destination_address_prefix = "10.40.18.0/28"
        }
        AllowWorkerToHcp6443 = {
          priority                   = 110
          direction                  = "Outbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "6443"
          source_address_prefix      = "10.40.16.0/23"
          destination_address_prefix = "10.40.18.0/28"
        }
        AllowHcpFromWorker443 = {
          priority                   = 120
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "443"
          source_address_prefix      = "10.40.16.0/23"
          destination_address_prefix = "10.40.18.0/28"
        }
        AllowHcpFromWorker8443 = {
          priority                   = 130
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "8443"
          source_address_prefix      = "10.40.16.0/23"
          destination_address_prefix = "10.40.18.0/28"
        }
      }
    }
  }

  tags = local.common_tags
}

module "aks_networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location
  vnet_name           = "yotest-aks-vnet"
  address_space       = ["10.40.32.0/20"]

  subnets = {
    aks-nodes = {
      address_prefixes = ["10.40.32.0/22"]
    }
  }

  network_security_groups = {}
  tags                    = local.common_tags
}

resource "azurerm_virtual_network_peering" "hub_to_aro" {
  name                      = "hub-to-aro-hcp"
  resource_group_name       = azurerm_resource_group.dev.name
  virtual_network_name      = module.hub_networking.vnet_name
  remote_virtual_network_id = module.aro_hcp_networking.vnet_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "aro_to_hub" {
  name                      = "aro-hcp-to-hub"
  resource_group_name       = azurerm_resource_group.dev.name
  virtual_network_name      = module.aro_hcp_networking.vnet_name
  remote_virtual_network_id = module.hub_networking.vnet_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true
}

resource "azurerm_virtual_network_peering" "hub_to_aks" {
  name                      = "hub-to-aks"
  resource_group_name       = azurerm_resource_group.dev.name
  virtual_network_name      = module.hub_networking.vnet_name
  remote_virtual_network_id = module.aks_networking.vnet_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "aks_to_hub" {
  name                      = "aks-to-hub"
  resource_group_name       = azurerm_resource_group.dev.name
  virtual_network_name      = module.aks_networking.vnet_name
  remote_virtual_network_id = module.hub_networking.vnet_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = true
}
