resource "azurerm_private_dns_resolver" "hub" {
  name                = "yotest-hub-dns-resolver"
  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location
  virtual_network_id  = module.hub_networking.vnet_id

  tags = local.common_tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "hub" {
  name                    = "yotest-hub-dns-inbound"
  location                = var.location
  private_dns_resolver_id = azurerm_private_dns_resolver.hub.id

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = module.hub_networking.subnet_ids["dns-inbound"]
  }

  tags = local.common_tags
}

output "dns_resolver_inbound_ip" {
  description = "Private IP address of the hub DNS resolver inbound endpoint"
  value       = azurerm_private_dns_resolver_inbound_endpoint.hub.ip_configurations[0].private_ip_address
}