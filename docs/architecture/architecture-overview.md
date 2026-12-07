# Enterprise Azure Kubernetes Platform — Architecture Overview

## 1. Purpose

This portfolio presents a target enterprise Azure platform architecture combining Azure Red Hat OpenShift with Hosted Control Planes (ARO HCP), Azure Kubernetes Service (AKS), Terraform and Argo CD.

It demonstrates infrastructure architecture, network segmentation, identity and access design, security controls, GitOps, operational readiness and cost governance.

**Implementation status:** Terraform configuration, documentation and local validation are available in the repository. The Azure environment has not been deployed. This is not a production-certified or organizationally approved landing zone.

## 2. Logical architecture

```mermaid
flowchart TB
    Entra["Microsoft Entra ID"]
    Git["Git repository"]
    TF["Terraform"]
    Argo["Argo CD"]

    subgraph Azure["Azure subscription — target development environment"]
      subgraph Hub["Hub VNet — 10.40.0.0/20"]
        Shared["Shared services subnet"]
        Gateway["GatewaySubnet — temporary P2S VPN"]
        DNS["DNS Private Resolver inbound endpoint"]
      end

      subgraph ARO["ARO HCP spoke — 10.40.16.0/20"]
        Worker["Worker subnet"]
        Integration["Delegated HCP integration subnet"]
        AROCluster["ARO HCP cluster — opt-in"]
      end

      subgraph AKS["AKS spoke — 10.40.32.0/20"]
        AKSNode["AKS node subnet"]
        AKSCluster["Private AKS cluster — opt-in"]
      end

      Vault["Azure Key Vault — CMK prerequisite"]
      Monitor["Azure Monitor / Log Analytics — planned"]
    end

    Git --> TF
    Git --> Argo
    TF --> Hub
    TF --> ARO
    TF --> AKS
    Entra --> AKSCluster
    Argo --> AROCluster
    Argo --> AKSCluster
    Hub <--> ARO
    Hub <--> AKS
    AROCluster --> Worker
    AROCluster --> Integration
    AKSCluster --> AKSNode
    AROCluster --> Vault
    AROCluster -. telemetry design .-> Monitor
    AKSCluster -. telemetry design .-> Monitor
```

The diagram represents the intended design, not a deployed environment. Dashed operational integrations are planned capabilities.

## 3. Deployment and implementation status

| Capability | Repository status |
|---|---|
| Hub, ARO HCP and AKS network modules | Terraform implemented and locally validated |
| VNet peering | Terraform implemented |
| ARO worker and delegated integration subnets | Terraform implemented |
| Shared ARO HCP NSG | Terraform implemented and module tests passed |
| AKS cluster module | Implemented; opt-in and not deployed |
| ARO HCP cluster module and 13 identities | Implemented; opt-in and not deployed |
| Temporary P2S VPN Gateway configuration | Terraform implemented; not deployed |
| DNS Private Resolver configuration | Terraform implemented; not deployed |
| Argo CD AppProject, root Application and demo workload | Manifests implemented; Argo CD not installed |
| Key Vault and CMK | Existing Key Vault/key prerequisite; project deployment not completed |
| Azure Monitor / Log Analytics | Operational design documented; not provisioned |
| Backup and disaster recovery | Runbooks and requirements documented; not tested |
| Azure infrastructure deployment | Not performed |

The normal development configuration keeps both Kubernetes cluster flags disabled. The repository has passed local Terraform validation and module tests; this does not constitute live Azure service validation.

## 4. Network architecture

### Hub VNet

Address space: `10.40.0.0/20`

Subnets:
- Shared services: `10.40.0.0/24`
- GatewaySubnet: `10.40.1.0/27`
- DNS Resolver inbound: `10.40.2.0/28`

The Terraform design includes a temporary Point-to-Site VPN Gateway and DNS Private Resolver inbound endpoint to support private administration. Neither has been deployed or tested.

### ARO HCP spoke

Address space: `10.40.16.0/20`

- Dedicated worker subnet.
- Dedicated integration subnet delegated to `Microsoft.RedHatOpenShift/hcpOpenShiftClusters`.
- Shared NSG configuration for the required worker and integration subnet traffic.
- Private API and private ingress are the module defaults.

The integration subnet must meet service-specific sizing and delegation requirements. Machine, pod and service CIDRs must not overlap.

### AKS spoke

Address space: `10.40.32.0/20`

- Dedicated node subnet.
- Azure CNI Overlay with Cilium.
- Private API endpoint by default.
- Separate pod and service CIDRs.

The private cluster requires a working administrative network path and correct private DNS resolution. The intended hub DNS integration requires validation against the actual AKS-managed private DNS zone.

### Routing and connectivity boundaries

Four VNet peering resources connect the hub and two spokes.

VNet peering provides private connectivity between peered VNets. It does not automatically provide:
- Centralized firewall inspection.
- Forced tunnelling or centralized egress.
- Internet connectivity.
- On-premises connectivity.
- DNS forwarding or private DNS zone links.

These capabilities require separate routing, firewall, gateway and DNS configuration.

## 5. Identity and security architecture

### AKS

- User-assigned managed identity.
- Subnet-scoped Network Contributor assignment.
- Microsoft Entra integration and Azure RBAC.
- Group-based cluster administration.
- OIDC and Workload Identity.
- Local accounts disabled.

The intended AKS administrator group must be explicitly approved before cluster provisioning. No group membership or tenant permissions are changed by this repository.

### ARO HCP

- Thirteen dedicated user-assigned identities in the Terraform design.
- Service-specific role assignments.
- Customer-managed etcd encryption using an RSA 2048 Key Vault key.
- Private API and ingress defaults.

Identity definitions and role assignments are implemented in Terraform, but have not been verified through a live cluster deployment.

### Application security

- No credentials or private keys should be committed to Git.
- Use approved external secret management for application secrets.
- Apply namespace-scoped network policies.
- Use least-privilege identities and role assignments.

## 6. GitOps architecture

Argo CD is the intended continuous reconciliation engine.

The repository contains:
- A scoped AppProject.
- A root Application.
- A Kustomize demo application.
- Namespace-scoped NetworkPolicy examples.

Argo CD is not installed, and application reconciliation has not been tested against a live cluster.

## 7. Operations, availability and disaster recovery

The initial target is a single-region development environment in Central India.

Before production adoption:
- Define RTO and RPO with application owners.
- Validate availability-zone and node-pool options.
- Configure monitoring, alerts and log retention.
- Test application and persistent-volume restore procedures.
- Document cluster upgrades and node replacement.
- Test credential and certificate rotation.
- Validate secondary-region recovery.
- Verify managed resource group and persistent resource cleanup.

Managed Kubernetes control planes do not remove application backup, recovery or data-protection responsibilities.

## 8. Design limitations

This is a portfolio implementation, not a production-certified reference landing zone.

The following remain unverified until deployment:
- Azure service availability and API compatibility.
- Regional VM capacity and quota.
- ARO HCP identity and role assignment behavior.
- Private DNS resolution and VPN connectivity.
- AKS and ARO HCP lifecycle operations.
- Argo CD installation and reconciliation.
- Monitoring, backup and disaster recovery.
- Actual billed costs.

All infrastructure provisioning requires a reviewed Terraform plan, verified prerequisites, cost approval and explicit authorization.