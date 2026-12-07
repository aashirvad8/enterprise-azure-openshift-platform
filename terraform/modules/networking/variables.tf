variable "resource_group_name" {
  description = "Name of the existing resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "address_space" {
  description = "Virtual network address space"
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0
    error_message = "The virtual network must have at least one address space."
  }

  validation {
    condition = alltrue([
      for prefix in var.address_space :
      can(cidrnetmask(prefix))
    ])
    error_message = "Every VNet address space entry must be a valid IPv4 CIDR."
  }
}

variable "subnets" {
  description = "Subnet definitions with optional service delegation"
  type = map(object({
    address_prefixes = list(string)
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = optional(list(string))
    }))
  }))

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) :
      length(subnet.address_prefixes) > 0
    ])
    error_message = "Every subnet must have at least one address prefix."
  }

  validation {
    condition = alltrue(flatten([
      for subnet in values(var.subnets) : [
        for prefix in subnet.address_prefixes :
        can(cidrnetmask(prefix))
      ]
    ]))
    error_message = "Every subnet address prefix must be a valid IPv4 CIDR."
  }
}

variable "network_security_groups" {
  description = "Optional NSGs mapped to subnet names, with configurable rules"
  type = map(object({
    subnet_name  = optional(string)
    subnet_names = optional(list(string), [])
    rules = map(object({
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for nsg in values(var.network_security_groups) :
      (
        (nsg.subnet_name != null && contains(keys(var.subnets), nsg.subnet_name)) ||
        (length(nsg.subnet_names) > 0 && alltrue([
          for subnet_name in nsg.subnet_names : contains(keys(var.subnets), subnet_name)
        ]))
      )
    ])
    error_message = "Every NSG must reference one or more subnets defined in the subnets map."
  }

  validation {
    condition = alltrue(flatten([
      for nsg in values(var.network_security_groups) : [
        for rule in values(nsg.rules) :
        rule.priority >= 100 && rule.priority <= 4096
      ]
    ]))
    error_message = "NSG rule priorities must be between 100 and 4096."
  }

  validation {
    condition = alltrue(flatten([
      for nsg in values(var.network_security_groups) : [
        for rule in values(nsg.rules) :
        contains(["Inbound", "Outbound"], rule.direction)
      ]
    ]))
    error_message = "NSG rule direction must be Inbound or Outbound."
  }

  validation {
    condition = alltrue(flatten([
      for nsg in values(var.network_security_groups) : [
        for rule in values(nsg.rules) :
        contains(["Allow", "Deny"], rule.access)
      ]
    ]))
    error_message = "NSG rule access must be Allow or Deny."
  }

  validation {
    condition = alltrue(flatten([
      for nsg in values(var.network_security_groups) : [
        for rule in values(nsg.rules) :
        contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], rule.protocol)
      ]
    ]))
    error_message = "NSG rule protocol must be Tcp, Udp, Icmp, Esp, Ah or *."
  }

  validation {
    condition = alltrue([
      for nsg in values(var.network_security_groups) :
      length(distinct([
        for rule in values(nsg.rules) : rule.priority
      ])) == length(nsg.rules)
    ])
    error_message = "NSG rule priorities must be unique within each NSG."
  }
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
