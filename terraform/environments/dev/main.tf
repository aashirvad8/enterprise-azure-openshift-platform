
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "dev" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "enterprise-azure-openshift-platform"
    environment = var.environment
    managed_by  = "terraform"
  }
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.dev.name
  location            = azurerm_resource_group.dev.location
  vnet_name           = "yotest-dev-vnet"
  address_space       = ["10.40.0.0/16"]

  subnets = {
    aro-worker = {
      address_prefixes = ["10.40.0.0/23"]
    }
    aro-control-plane = {
      address_prefixes = ["10.40.2.0/27"]
    }
    aks-planning = {
      address_prefixes = ["10.40.4.0/22"]
    }
    shared-services = {
      address_prefixes = ["10.40.8.0/24"]
    }
  }

  network_security_groups = {
    aro-worker = {
      subnet_name = "aro-worker"
      rules       = {}
    }
    aro-control-plane = {
      subnet_name = "aro-control-plane"
      rules       = {}
    }
    aks-planning = {
      subnet_name = "aks-planning"
      rules       = {}
    }
    shared-services = {
      subnet_name = "shared-services"
      rules       = {}
    }
  }

  tags = {
    project     = "enterprise-azure-openshift-platform"
    environment = var.environment
    managed_by  = "terraform"
  }
}
