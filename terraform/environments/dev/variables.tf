variable "subscription_id" {
  description = "Azure subscription used for the development environment"
  type        = string
}

variable "location" {
  description = "Azure region for future infrastructure deployment"
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "resource_group_name" {
  description = "Resource group naming convention for future deployment"
  type        = string
  default     = "yotest-az-rg-483721"
}


variable "enable_aks_cluster" {
  description = "Explicitly enable AKS cluster provisioning; leave false for networking-only plans"
  type        = bool
  default     = false
}

variable "aks_admin_group_object_ids" {
  description = "Microsoft Entra security group object IDs for AKS Azure RBAC administrators"
  type        = list(string)
  default     = []
}

variable "aks_kubernetes_version" {
  description = "Optional supported AKS version; null uses the Azure default"
  type        = string
  default     = null
  nullable    = true
}

variable "aks_system_node_count" {
  description = "AKS system node count when cluster provisioning is enabled"
  type        = number
  default     = 2
}

variable "enable_aro_hcp_cluster" {
  description = "Explicitly enable ARO HCP cluster provisioning; leave false for networking-only plans"
  type        = bool
  default     = false
}

variable "aro_hcp_key_vault_id" {
  description = "Existing Key Vault resource ID for ARO HCP etcd encryption"
  type        = string
  default     = ""
}

variable "aro_hcp_key_vault_name" {
  description = "Existing Key Vault name for ARO HCP etcd encryption"
  type        = string
  default     = ""
}

variable "aro_hcp_key_name" {
  description = "Existing RSA 2048 Key Vault key name"
  type        = string
  default     = "etcd-data-kms-encryption-key"
}

variable "aro_hcp_key_version" {
  description = "Pinned Key Vault key version for ARO HCP"
  type        = string
  default     = ""
}

variable "aro_hcp_cluster_version" {
  description = "Supported ARO HCP OpenShift minor version (X.Y); set after regional preflight"
  type        = string
  default     = ""
}

variable "aro_hcp_node_pool_version" {
  description = "Supported ARO HCP node pool patch version (X.Y.Z); set after regional preflight"
  type        = string
  default     = ""
}


variable "aro_hcp_key_vault_visibility" {
  description = "Key Vault connectivity mode; Private requires a preconfigured private endpoint and DNS"
  type        = string
  default     = "Public"
}
