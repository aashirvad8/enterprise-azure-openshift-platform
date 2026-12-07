# Reusable Azure networking module

Creates one virtual network, configurable standard/delegated subnets, optional NSGs and subnet associations.

A single NSG can be associated with multiple subnets by using `subnet_names`; the legacy `subnet_name` input remains supported for a single-subnet association.

The module validates IPv4 CIDRs, VNet/subnet containment, overlapping VNet/subnet ranges, NSG rule priorities and rule fields. Delegated subnets are managed through AzAPI so the ARO HCP service delegation can be represented.

Resource creation occurs only when the module is called by a root configuration and Terraform apply is approved.
