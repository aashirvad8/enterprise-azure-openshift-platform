variable "subscription_id" {
  description = "Subscription ID used to form service role definition resource IDs"
  type        = string
}

variable "cluster_name" {
  description = "ARO HCP cluster name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_id" {
  description = "Resource group resource ID"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "worker_subnet_id" {
  description = "ARO worker subnet resource ID"
  type        = string
}

variable "integration_subnet_id" {
  description = "Delegated ARO HCP VNet integration subnet resource ID"
  type        = string
}

variable "vnet_id" {
  description = "ARO HCP VNet resource ID"
  type        = string
}

variable "network_security_group_id" {
  description = "One NSG associated with both ARO worker and integration subnets"
  type        = string
}

variable "key_vault_id" {
  description = "Existing Key Vault resource ID with RBAC authorization enabled"
  type        = string
}

variable "key_vault_name" {
  description = "Existing Key Vault name containing the RSA 2048 etcd encryption key"
  type        = string
}

variable "key_name" {
  description = "Existing RSA 2048 Key Vault key name"
  type        = string
  default     = "etcd-data-kms-encryption-key"
}

variable "key_version" {
  description = "Explicit version of the customer-managed etcd encryption key"
  type        = string

  validation {
    condition     = length(var.key_version) > 0
    error_message = "Set an existing Key Vault key version before enabling ARO HCP."
  }
}

variable "cluster_version" {
  description = "ARO HCP OpenShift minor version, for example 4.22"
  type        = string

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+$", var.cluster_version))
    error_message = "cluster_version must use X.Y format, for example 4.22; verify supported versions in the target region before deployment."
  }
}

variable "node_pool_version" {
  description = "ARO HCP node pool patch version, for example 4.22.1"
  type        = string

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.node_pool_version))
    error_message = "node_pool_version must use X.Y.Z format and match the selected cluster minor version."
  }
}

variable "node_pool_name" {
  description = "Initial worker node pool name"
  type        = string
  default     = "workers"
}

variable "node_vm_size" {
  description = "Supported ARO HCP worker VM size in the selected region"
  type        = string
  default     = "Standard_D8s_v5"
}

variable "node_replicas" {
  description = "Initial ARO HCP worker node count"
  type        = number
  default     = 2

  validation {
    condition     = var.node_replicas >= 2 && var.node_replicas <= 500
    error_message = "Use at least two worker nodes; the service maximum across all node pools is 500."
  }
}

variable "machine_cidr" {
  description = "Must encompass every ARO cluster VNet subnet and remain non-overlapping with pod/service CIDRs"
  type        = string
  default     = "10.40.16.0/20"
}

variable "pod_cidr" {
  description = "OpenShift pod network CIDR"
  type        = string
  default     = "10.128.0.0/14"
}

variable "service_cidr" {
  description = "OpenShift service network CIDR"
  type        = string
  default     = "172.30.0.0/16"
}

variable "host_prefix" {
  description = "Per-node pod subnet prefix length"
  type        = number
  default     = 23
}

variable "api_visibility" {
  description = "API server visibility; Private requires private network connectivity"
  type        = string
  default     = "Private"

  validation {
    condition     = contains(["Private", "Public"], var.api_visibility)
    error_message = "api_visibility must be Private or Public."
  }
}

variable "ingress_visibility" {
  description = "Default application ingress visibility"
  type        = string
  default     = "Private"

  validation {
    condition     = contains(["Private", "Public"], var.ingress_visibility)
    error_message = "ingress_visibility must be Private or Public."
  }
}

variable "crypto_restrictions" {
  description = "Worker-node cryptographic mode; immutable after cluster creation"
  type        = string
  default     = "None"

  validation {
    condition     = contains(["None", "FIPS"], var.crypto_restrictions)
    error_message = "crypto_restrictions must be None or FIPS."
  }
}

variable "tags" {
  description = "Azure resource tags"
  type        = map(string)
  default     = {}
}


variable "key_vault_visibility" {
  description = "How the HCP service reaches Key Vault; Private requires a private endpoint and DNS path"
  type        = string
  default     = "Public"

  validation {
    condition     = contains(["Public", "Private"], var.key_vault_visibility)
    error_message = "key_vault_visibility must be Public or Private."
  }
}
