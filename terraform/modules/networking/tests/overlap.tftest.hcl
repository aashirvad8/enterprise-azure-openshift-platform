mock_provider "azurerm" {}

run "reject_overlapping_subnets" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      subnet-a = {
        address_prefixes = ["10.50.0.0/23"]
      }
      subnet-b = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {}
  }

  expect_failures = [
    azurerm_virtual_network.main
  ]
}

run "accept_non_overlapping_subnets" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name            = "test-vnet"
    address_space        = ["10.50.0.0/16"]

    subnets = {
      subnet-a = {
        address_prefixes = ["10.50.0.0/24"]
      }
      subnet-b = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {}
  }
}
run "reject_subnet_outside_vnet" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      subnet-outside = {
        address_prefixes = ["10.60.0.0/24"]
      }
    }

    network_security_groups = {}
  }

  expect_failures = [
    azurerm_virtual_network.main
  ]
}
run "accept_subnet_in_second_vnet_range" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"

    address_space = [
      "10.50.0.0/16",
      "10.60.0.0/16"
    ]

    subnets = {
      subnet-secondary = {
        address_prefixes = ["10.60.1.0/24"]
      }
    }

    network_security_groups = {}
  }
}
run "reject_subnet_crossing_vnet_boundary" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/24"]

    subnets = {
      subnet-crossing = {
        address_prefixes = ["10.50.0.0/23"]
      }
    }

    network_security_groups = {}
  }

  expect_failures = [
    azurerm_virtual_network.main
  ]
}
run "reject_overlapping_vnet_address_spaces" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"

    address_space = [
      "10.50.0.0/16",
      "10.50.1.0/24"
    ]

    subnets = {}

    network_security_groups = {}
  }

  expect_failures = [
    azurerm_virtual_network.main
  ]
}
run "accept_non_overlapping_vnet_address_spaces" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"

    address_space = [
      "10.50.0.0/16",
      "10.60.0.0/16"
    ]

    subnets = {}

    network_security_groups = {}
  }
}