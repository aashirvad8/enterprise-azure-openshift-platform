resource "azurerm_public_ip" "vpn_gateway" {
  name                = "yotest-vpn-gateway-pip"
  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location

  allocation_method = "Static"
  sku               = "Standard"
  sku_tier          = "Regional"

  tags = local.common_tags
}

resource "azurerm_virtual_network_gateway" "vpn" {
  name                = "yotest-vpn-gateway"
  resource_group_name = azurerm_resource_group.dev.name
  location            = var.location

  type     = "Vpn"
  vpn_type = "RouteBased"
  sku      = "VpnGw1AZ"

  active_active = false
  bgp_enabled   = false

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vpn_gateway.id
    subnet_id                     = module.hub_networking.subnet_ids["GatewaySubnet"]
    private_ip_address_allocation = "Dynamic"
  }

  vpn_client_configuration {
    address_space        = ["172.16.201.0/24"]
    vpn_auth_types       = ["Certificate"]
    vpn_client_protocols = ["OpenVPN"]

    root_certificate {
      name             = "yotest-p2s-root"
      public_cert_data = trimspace(file("${path.module}/certs/yotest-p2s-root.b64"))
    }
  }

  tags = local.common_tags
}

output "vpn_gateway_public_ip" {
  description = "Public IP address of the temporary Point-to-Site VPN Gateway"
  value       = azurerm_public_ip.vpn_gateway.ip_address
}