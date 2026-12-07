locals {
  subnet_prefixes = flatten([
    for subnet_name, subnet in var.subnets : [
      for prefix in subnet.address_prefixes : {
        subnet_name = subnet_name
        prefix      = prefix

        first_ip = sum([
          for i, octet in split(".", cidrhost(prefix, 0)) :
          tonumber(octet) * pow(256, 3 - i)
        ])

        last_ip = sum([
          for i, octet in split(".", cidrhost(prefix, -1)) :
          tonumber(octet) * pow(256, 3 - i)
        ])
      }
    ]
  ])

  subnet_prefix_pairs = flatten([
    for i, first in local.subnet_prefixes : [
      for j, second in local.subnet_prefixes : {
        first  = first
        second = second
      } if i < j
    ]
  ])

  vnet_ranges = [
    for prefix in var.address_space : {
      first_ip = sum([
        for i, octet in split(".", cidrhost(prefix, 0)) :
        tonumber(octet) * pow(256, 3 - i)
      ])

      last_ip = sum([
        for i, octet in split(".", cidrhost(prefix, -1)) :
        tonumber(octet) * pow(256, 3 - i)
      ])
    }
  ]

  vnet_prefix_pairs = flatten([
    for i, first in local.vnet_ranges : [
      for j, second in local.vnet_ranges : {
        first  = first
        second = second
      } if i < j
    ]
  ])
}

resource "azurerm_virtual_network" "main" {
  name                = var.vnet_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags

  lifecycle {
    precondition {
      condition = alltrue([
        for pair in local.vnet_prefix_pairs :
        pair.first.last_ip < pair.second.first_ip ||
        pair.second.last_ip < pair.first.first_ip
      ])
      error_message = "VNet address prefixes must not overlap."
    }

    precondition {
      condition = alltrue([
        for pair in local.subnet_prefix_pairs :
        pair.first.last_ip < pair.second.first_ip ||
        pair.second.last_ip < pair.first.first_ip
      ])
      error_message = "Subnet address prefixes must not overlap."
    }

    precondition {
      condition = alltrue([
        for subnet in local.subnet_prefixes :
        anytrue([
          for vnet in local.vnet_ranges :
          subnet.first_ip >= vnet.first_ip &&
          subnet.last_ip <= vnet.last_ip
        ])
      ])
      error_message = "Every subnet address prefix must be fully contained within a VNet address space."
    }
  }
}

# Standard subnets are managed by AzureRM.
resource "azurerm_subnet" "main" {
  for_each = {
    for name, subnet in var.subnets : name => subnet
    if subnet.delegation == null
  }

  name                 = each.key
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = each.value.address_prefixes
}

# Delegated subnets are managed by AzAPI because the current
# AzureRM subnet schema does not accept the ARO HCP service name.
resource "azapi_resource" "delegated_subnet" {
  for_each = {
    for name, subnet in var.subnets : name => subnet
    if subnet.delegation != null
  }

  type      = "Microsoft.Network/virtualNetworks/subnets@2024-05-01"
  name      = each.key
  parent_id = azurerm_virtual_network.main.id

  body = {
    properties = {
      addressPrefixes = each.value.address_prefixes

      delegations = [
        {
          name = each.value.delegation.name

          properties = merge(
            {
              serviceName = each.value.delegation.service_name
            },
            each.value.delegation.actions == null ? {} : {
              actions = each.value.delegation.actions
            }
          )
        }
      ]
    }
  }
}

locals {
  subnet_ids = merge(
    {
      for name, subnet in azurerm_subnet.main :
      name => subnet.id
    },
    {
      for name, subnet in azapi_resource.delegated_subnet :
      name => subnet.id
    }
  )
}

resource "azurerm_network_security_group" "main" {
  for_each = var.network_security_groups

  name                = "${var.vnet_name}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  dynamic "security_rule" {
    for_each = each.value.rules

    content {
      name                       = security_rule.key
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

locals {
  nsg_subnet_associations = {
    for association in flatten([
      for nsg_name, nsg in var.network_security_groups : [
        for subnet_name in(
          length(nsg.subnet_names) > 0 ? nsg.subnet_names :
          (nsg.subnet_name == null ? [] : [nsg.subnet_name])
          ) : {
          key         = "${nsg_name}/${subnet_name}"
          nsg_name    = nsg_name
          subnet_name = subnet_name
        }
      ]
    ]) : association.key => association
  }
}

resource "azurerm_subnet_network_security_group_association" "main" {
  for_each = local.nsg_subnet_associations

  subnet_id                 = local.subnet_ids[each.value.subnet_name]
  network_security_group_id = azurerm_network_security_group.main[each.value.nsg_name].id
}
