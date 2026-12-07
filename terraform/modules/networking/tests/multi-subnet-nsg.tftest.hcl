mock_provider "azurerm" {}

run "associate_one_nsg_to_worker_and_integration_subnets" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-aro-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      worker = {
        address_prefixes = ["10.50.0.0/23"]
      }
      integration = {
        address_prefixes = ["10.50.2.0/28"]
        delegation = {
          name         = "aro-hcp-delegation"
          service_name = "Microsoft.RedHatOpenShift/hcpOpenShiftClusters"
        }
      }
    }

    network_security_groups = {
      aro-hcp = {
        subnet_names = ["worker", "integration"]
        rules = {
          allow_https = {
            priority                   = 100
            direction                  = "Inbound"
            access                     = "Allow"
            protocol                   = "Tcp"
            source_port_range          = "*"
            destination_port_range     = "443"
            source_address_prefix      = "10.50.0.0/23"
            destination_address_prefix = "10.50.2.0/28"
          }
        }
      }
    }
  }

  assert {
    condition = (
      contains(keys(azurerm_subnet_network_security_group_association.main), "aro-hcp/worker") &&
      contains(keys(azurerm_subnet_network_security_group_association.main), "aro-hcp/integration")
    )
    error_message = "The shared ARO HCP NSG must be associated with both worker and integration subnets."
  }
}
