
mock_provider "azurerm" {}

run "reject_nsg_unknown_subnet" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "missing-subnet"
        rules       = {}
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "reject_nsg_invalid_priority" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          invalid = {
            priority                   = 50
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "reject_nsg_duplicate_priorities" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          rule1 = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
          rule2 = {
            priority                   = 100
            direction                  = "Outbound"
            access                     = "Deny"
            protocol                   = "Udp"
            source_port_range          = "*"
            destination_port_range     = "53"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "reject_nsg_invalid_direction" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          invalid = {
            priority                   = 100
            direction                  = "Sideways"
            access                     = "Allow"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "reject_nsg_invalid_access" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          invalid = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Maybe"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "reject_nsg_invalid_protocol" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          invalid = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Sctp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }

  expect_failures = [var.network_security_groups]
}

run "accept_valid_nsg_rule" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      app = {
        address_prefixes = ["10.50.1.0/24"]
      }
    }

    network_security_groups = {
      app = {
        subnet_name = "app"
        rules = {
          allow_https = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "*"
            destination_address_prefix = "*"
          }
        }
      }
    }
  }
}
