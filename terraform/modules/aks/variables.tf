variable "name" {
  description = "AKS cluster name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group name"
  type        = string
}

variable "node_subnet_id" {
  description = "Existing subnet ID for AKS nodes"
  type        = string
}

variable "admin_group_object_ids" {
  description = "Microsoft Entra group object IDs allowed to administer the cluster"
  type        = list(string)

  validation {
    condition     = length(var.admin_group_object_ids) > 0
    error_message = "Provide at least one Entra security group object ID; do not use a personal user account as a permanent cluster admin."
  }
}

variable "kubernetes_version" {
  description = "Optional supported Kubernetes version; null uses the Azure default"
  type        = string
  default     = null
  nullable    = true
}

variable "system_node_vm_size" {
  description = "System node pool VM size"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "system_node_count" {
  description = "Initial system node count"
  type        = number
  default     = 2

  validation {
    condition     = var.system_node_count >= 2 && var.system_node_count <= 10
    error_message = "Use between 2 and 10 system nodes for this portfolio baseline."
  }
}

variable "pod_cidr" {
  description = "Non-overlapping Azure CNI Overlay pod CIDR"
  type        = string
  default     = "10.244.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.pod_cidr))
    error_message = "pod_cidr must be a valid IPv4 CIDR."
  }
}

variable "service_cidr" {
  description = "Non-overlapping Kubernetes service CIDR"
  type        = string
  default     = "172.31.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.service_cidr))
    error_message = "service_cidr must be a valid IPv4 CIDR."
  }
}

variable "dns_service_ip" {
  description = "DNS service IP within service_cidr"
  type        = string
  default     = "172.31.0.10"
}

variable "private_cluster_enabled" {
  description = "Keep the Kubernetes API private"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Azure resource tags"
  type        = map(string)
  default     = {}
}


variable "user_node_vm_size" {
  description = "VM size for the application/user node pool"
  type        = string
  default     = "Standard_D4s_v5"
}

variable "user_node_count" {
  description = "Initial application node count for development"
  type        = number
  default     = 1

  validation {
    condition     = var.user_node_count >= 1 && var.user_node_count <= 10
    error_message = "Use between 1 and 10 user nodes for this portfolio baseline."
  }
}
