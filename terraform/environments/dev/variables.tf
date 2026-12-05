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
