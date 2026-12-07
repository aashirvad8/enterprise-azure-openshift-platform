# ADR-002: Hub-and-Spoke Network Architecture

- Status: Proposed
- Date: 2026-12-06

## Context

The enterprise platform requires Azure Red Hat OpenShift (ARO) Hosted
Control Planes (HCP), Azure Kubernetes Service (AKS), shared platform
services, secure connectivity, controlled ingress and egress, and
integration with enterprise services.

ARO HCP has different networking requirements from standard ARO.
Its control plane is hosted in a Red Hat-managed Azure environment,
while worker nodes run in the customer subscription.

The HCP cluster requires a dedicated VNet integration subnet in the
same VNet as its worker subnet. The integration subnet must not be
shared with worker or node-pool subnets.

## Decision

Adopt a hub-and-spoke architecture with separate platform VNets.

### Hub responsibilities

- Centralized connectivity and routing.
- Firewall and traffic inspection.
- Hybrid connectivity through VPN or ExpressRoute where required.
- Private DNS and DNS forwarding.
- Shared network governance and security services.
- Controlled ingress and egress architecture.

### ARO HCP spoke

- Dedicated ARO HCP virtual network.
- Dedicated worker subnet or node-pool subnets.
- Dedicated VNet integration subnet.
- VNet integration subnet delegated to:
  Microsoft.RedHatOpenShift/hcpOpenShiftClusters
- One shared NSG associated with both the worker and integration subnets, with the required worker-to-control-plane connectivity rules.
- Cluster machine, pod and service CIDR planning.
- Private API and application ingress design.

The VNet integration subnet must:
- Be at least /28.
- Be in the same VNet as the worker subnet.
- Be separate from all worker and node-pool subnets.
- Have the required service delegation.

Required HCP NSG traffic to validate:

- Worker subnet outbound to the parent cluster subnet:
  TCP 443 and 6443.
- VNet integration subnet inbound from the worker subnet:
  TCP 443 and 8443.

### AKS spoke

- Dedicated AKS virtual network.
- Dedicated AKS node subnet or subnets.
- Separate pod and service CIDR planning.
- Private cluster connectivity where required.
- AKS-specific network security and egress controls.

### Shared services

Shared services will be hosted in an appropriately governed
hub or dedicated shared-services network.

Examples include:
- Azure Container Registry.
- Key Vault.
- Private DNS.
- Azure Monitor and Log Analytics integration.
- Central identity and security integrations.

### IP address planning

- All VNet address spaces must be non-overlapping.
- ARO HCP machine CIDR must encompass the required cluster VNet
  subnet ranges.
- ARO HCP machine, pod and service CIDRs must not overlap.
- Pod and service CIDRs must not conflict with enterprise networks
  or external services accessed by the cluster.
- AKS pod, service and node address ranges must be planned separately.
- Future node pools, availability zones and growth must be considered.

Final CIDR allocations remain subject to enterprise IPAM and
platform-specific validation.

## Rationale

- Isolates ARO and AKS network requirements.
- Avoids unnecessary coupling between Kubernetes platforms.
- Supports centralized security and connectivity governance.
- Allows independent platform scaling and network policy management.
- Supports enterprise hybrid connectivity.
- Makes platform-specific routing and troubleshooting easier.

## Consequences

- More VNets and peering relationships must be managed.
- Firewall, gateway, DNS and monitoring services may introduce costs.
- IP address allocation requires centralized planning.
- HCP integration subnet delegation must be implemented in Terraform.
- HCP NSG rules must be validated against current Microsoft requirements.
- AKS networking must be validated independently.
- Private API, ingress, DNS and egress designs require further work.
- The customer remains responsible for monitoring its network
  connectivity and application data protection.

## Existing Terraform design impact

The current development network plan is provisional and has not
been deployed.

The following changes are required before infrastructure deployment:

- Rename the planned aro-control-plane subnet to
  aro-hcp-integration.
- Configure the required HCP subnet delegation.
- Retain a separate ARO worker subnet.
- Move AKS networking into a separate spoke VNet.
- Place shared services in the approved hub or shared-services network.
- Revalidate all CIDRs, NSG rules and routing.

The current /28 integration subnet meets the documented HCP minimum.
Its final size must still be confirmed against the approved node-pool
and future growth plan.

## Alternatives considered

- Flat network shared by ARO, AKS and shared services.
- Independent VNets without centralized hub connectivity.
- Standard ARO architecture with dedicated control-plane and
  worker subnets.
- Separate networking for every workload without shared governance.

## References

- Microsoft: Plan your HCP cluster network
  https://learn.microsoft.com/en-us/azure/openshift/howto-plan-cluster-network

- Microsoft: HCP service definition
  https://learn.microsoft.com/en-us/azure/openshift/openshift-hosted-service-definition

- Microsoft: ARO networking concepts
  https://learn.microsoft.com/en-us/azure/openshift/concepts-networking

- Microsoft: Standard and HCP architecture comparison
  https://learn.microsoft.com/en-us/azure/openshift/concepts-classic-hosted-control-planes-comparison
