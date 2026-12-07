# Portfolio Walkthrough — Enterprise Azure OpenShift and AKS Platform

## 5–7 minute architecture walkthrough

### 1. Business problem

The target enterprise needs a governed Kubernetes platform capable of supporting workloads that require Red Hat OpenShift alongside Azure-native Kubernetes workloads.

The architecture addresses network isolation, identity and security standardization, infrastructure automation, application delivery, operational readiness and cost governance.

This repository demonstrates the architecture and its Terraform implementation. The Azure environment has not been deployed.

### 2. Platform decision

ARO HCP is the selected OpenShift platform for workloads requiring OpenShift Projects, Routes, Operators and OpenShift-specific lifecycle capabilities.

AKS complements it for Kubernetes-native workloads and Azure integrations.

Standard ARO remains an alternative where the organization requires its traditional control-plane infrastructure model.

Running both ARO HCP and AKS is not automatically cheaper. Workload placement must be justified by application compatibility, platform requirements, engineering skills and total cost of ownership.

The platform selection is an architectural decision, not a claim that either cluster has been deployed or service availability has been verified for this environment.

### 3. Network design

The network foundation uses a hub and two dedicated spokes:

- Hub for shared network services.
- ARO HCP spoke with worker and delegated integration subnets.
- AKS spoke with its own node subnet.

The ARO integration subnet is delegated to `Microsoft.RedHatOpenShift/hcpOpenShiftClusters`. A shared NSG is associated with both ARO subnets to represent the selected service network model.

Four peering resources connect the hub and spokes bidirectionally.

The Terraform configuration also includes:
- A temporary Point-to-Site VPN Gateway using certificate authentication.
- A DNS Private Resolver inbound endpoint.
- Dedicated GatewaySubnet and DNS Resolver subnets.

These connectivity components are implemented in Terraform but have not been deployed or tested in Azure.

VNet peering provides VNet connectivity only. Firewall inspection, centralized egress and on-premises connectivity are not implemented capabilities in this portfolio.

### 4. Infrastructure automation

Terraform modules separate reusable networking, AKS and ARO HCP concerns. CIDR validation and module tests help reduce configuration mistakes.

Cluster provisioning is opt-in. The normal development configuration keeps AKS and ARO HCP cluster creation disabled.

The ARO HCP module defines 13 dedicated managed identities and scoped role assignments, together with customer-managed etcd encryption using an existing Key Vault key as a prerequisite.

The AKS module defines:
- A user-assigned managed identity.
- Subnet-level permissions.
- Entra group-based Azure RBAC.
- A tainted system node pool and a separate application node pool.
- Cilium with Azure CNI Overlay.
- OIDC and Workload Identity.
- Private API access and disabled local accounts.

These are implemented configuration choices. They have not been verified through live cluster provisioning.

### 5. GitOps and application delivery

Argo CD is the intended GitOps reconciliation engine.

The repository contains:
- An AppProject with source, destination and resource-kind restrictions.
- A root Application.
- Kustomize application manifests.
- A demo workload with non-root execution and resource limits.
- A namespace-scoped NetworkPolicy example.

The manifests are implemented, but Argo CD has not been installed and reconciliation has not been tested against a live cluster.

### 6. Operations, security and cost

The operational model documents telemetry, alerting, upgrades, backup, disaster recovery and incident response.

The security documentation covers identity boundaries, least privilege, encryption, network policies and secret-handling practices.

The Central India planning estimate is approximately ₹1.34 lakh per 30-day month for the currently itemized infrastructure assumptions. A planning contingency of ₹1.6–1.8 lakh is documented.

This is not a final Azure quote. The estimate excludes or requires further verification of OpenShift licensing and hosted-control-plane fees, load balancers, additional public IPs, Key Vault, monitoring, data transfer, taxes and other managed-resource charges.

The estimate is for planning and cost-governance discussion only; no resources have been provisioned.

### 7. Deployment discipline

The repository does not claim to be deployed or production-tested.

Before any future provisioning, an engineer must verify:
- Service lifecycle and regional availability.
- Provider and API versions.
- VM SKU availability and quota.
- Identity permissions and role assignments.
- Private connectivity and DNS resolution.
- Complete pricing, including managed services and data transfer.
- Terraform plan contents and cleanup procedures.
- Subscription-owner approval and explicit deployment authorization.

No `terraform apply` has been performed as part of this portfolio.

## Suggested demo sequence

1. Show the architecture overview and architecture decision records.
2. Explain the hub-and-spoke network design, subnet boundaries and NSG strategy.
3. Show the networking Terraform module and its validation tests.
4. Show the ARO HCP identity and RBAC configuration, explaining the 13 identities.
5. Show the AKS module and its private API, Cilium and Workload Identity design.
6. Show the Argo CD AppProject, root Application and Kustomize overlay.
7. Show the security baseline, operational runbooks, cost estimate and deployment gates.
8. Run the repository validation script and explain the locally passed Terraform validation and module tests.

Do not run `terraform apply` or use the existing saved plan as deployment evidence.

## Design trade-offs to explain

- **ARO HCP vs Standard ARO:** Hosted control planes reduce customer-managed control-plane infrastructure, while introducing service lifecycle, identity, network and availability considerations.
- **ARO HCP vs AKS:** OpenShift capabilities and operator ecosystem versus Azure-managed Kubernetes and Azure integration.
- **Hub-and-spoke vs flat network:** Central governance and isolation at the cost of additional peering, routing and DNS complexity.
- **Private API vs public API:** Smaller exposure surface, but requires private DNS and a reliable administrative network path.
- **Azure CNI Overlay vs flat pod networking:** Reduces VNet IP consumption; pod IPs are not directly reachable from connected networks, and outbound pod traffic is translated to node IPs.
- **Free AKS tier vs Standard:** Lower development cost versus the absence of a control-plane uptime SLA.
- **Shared ARO NSG vs separate NSGs:** A shared NSG is the selected design for the two ARO subnets; individual rules must still constrain source and destination traffic appropriately.
- **Temporary P2S VPN vs permanent enterprise connectivity:** Provides a potential administrative access path for a lab, but does not replace an approved enterprise hybrid connectivity design.

## Claims to avoid

- Do not say the Azure environment or either Kubernetes cluster is deployed.
- Do not say the Terraform modules have been verified through live Azure provisioning.
- Do not say VPN connectivity or DNS resolution has been tested.
- Do not say Argo CD is installed or applications are reconciling.
- Do not say VNet peering provides firewall inspection or centralized egress.
- Do not say AKS Free tier includes an uptime SLA.
- Do not say managed Kubernetes removes application backup and disaster recovery responsibility.
- Do not claim ARO HCP is generally available without checking current service status.
- Do not present the planning estimate as a final monthly Azure bill.

## Portfolio status

**Implemented and locally validated:** Terraform modules and configuration, networking tests, AKS and ARO HCP module tests, documentation and GitOps manifests.

**Configured but not deployed:** Azure network infrastructure, VPN Gateway, DNS Private Resolver, AKS and ARO HCP resources.

**Documented but not live-tested:** GitOps operations, observability, backup, disaster recovery and operational runbooks.

**Deployment status:** No Azure resources have been created by this project.