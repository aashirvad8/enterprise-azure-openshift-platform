# Azure Red Hat OpenShift Hosted Control Planes module

Creates the ARO HCP cluster and initial node pool through the documented ARM resource types, plus the 13 user-assigned managed identities and scoped role assignments required by the service.

- Cluster resource: `Microsoft.RedHatOpenShift/hcpOpenShiftClusters@2026-10-01`
- Node pool resource: `Microsoft.RedHatOpenShift/hcpOpenShiftClusters/nodePools@2026-10-01`
- Provider: AzAPI `~> 2.14` and AzureRM `~> 4.0`

## Required inputs

- Resource group, VNet, worker subnet, integration subnet and one NSG associated with both ARO subnets.
- Existing RBAC-enabled Key Vault and a pinned RSA 2048 key name/version.
- A supported OpenShift minor version and a compatible node-pool patch version.
- A supported worker VM size and sufficient quota.
- An approved deployment principal with permission to create identities and role assignments.

The module defaults to private API and private default ingress. Private connectivity and DNS must exist before cluster creation. Key Vault visibility defaults to Public; Private requires an existing private endpoint and DNS configuration.

## Important

Microsoft's current ARO HCP documentation identifies the service as preview. Recheck service lifecycle, regional support, the exact ARM API version, supported OpenShift versions, VM sizes, quota and role definitions before deployment.

The module creates the identities and role assignments whenever it is instantiated and applied. The dev root does not instantiate it unless `enable_aro_hcp_cluster=true`. The module does not create the Key Vault, key, private endpoint, DNS zone, VPN, ExpressRoute or jump host.

ARO HCP's control plane is hosted by the service; customer worker VMs, disks, load balancers, networking and OpenShift licensing remain chargeable.
