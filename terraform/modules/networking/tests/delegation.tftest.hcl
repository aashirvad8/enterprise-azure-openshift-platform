mock_provider "azurerm" {}
mock_provider "azapi" {}

run "accept_aro_hcp_integration_delegation" {
  command = plan

  variables {
    resource_group_name = "test-rg"
    location            = "centralindia"
    vnet_name           = "test-aro-vnet"
    address_space       = ["10.50.0.0/16"]

    subnets = {
      aro-worker = {
        address_prefixes = ["10.50.0.0/23"]
      }

      aro-hcp-integration = {
        address_prefixes = ["10.50.2.0/28"]

        delegation = {
          name         = "aro-hcp-delegation"
          service_name = "Microsoft.RedHatOpenShift/hcpOpenShiftClusters"
        }
      }
    }

    network_security_groups = {}
  }

  assert {
    condition     = contains(keys(output.subnet_ids), "aro-hcp-integration")
    error_message = "The delegated ARO HCP integration subnet must be included in subnet_ids."
  }
}
