# Enterprise Azure Landing Zone — Architecture Overview

## 1. Purpose

This document describes a target enterprise architecture for hosting Azure Red Hat OpenShift (ARO) and Azure Kubernetes Service (AKS).

## 2. Logical architecture

```mermaid
flowchart TB
    T["Microsoft Entra ID Tenant"]
    T --> MG["Management Groups and Governance"]

    MG --> P["Platform Landing Zone"]
    MG --> L["Workload Landing Zones"]

    P --> C["Connectivity Subscription"]
    P --> M["Management and Security Services"]

    C --> H["Hub Virtual Network"]
    H --> FW["Firewall and Hybrid Connectivity"]
    H --> DNS["Private DNS"]

    L --> A["ARO Workload Environment"]
    L --> K["AKS Workload Environment"]

    A --> AS["ARO Spoke Network"]
    K --> KS["AKS Spoke Network"]

    AS --> H
    KS --> H

    M --> MON["Azure Monitor and Log Analytics"]
    M --> KV["Key Vault and Security Services"]

    G["Git Repository"] --> TF["Terraform"]
    TF --> P
    TF --> L

    G --> ARGO["Argo CD"]
    ARGO --> A
    ARGO --> K
```

## 3. Governance

The target hierarchy separates platform services from workload environments.

Proposed governance capabilities:
- Management groups and subscription organization.
- Azure Policy and compliance controls.
- Role-based access control.
- Resource tagging and cost allocation.
- Separate development and production boundaries.

The actual hierarchy will depend on tenant-level permissions and organizational governance requirements.

## 4. Network architecture

The target design uses hub-and-spoke networking.

### Hub
- Central connectivity.
- Firewall and traffic inspection.
- VPN or ExpressRoute integration where required.
- Private DNS resolution.
- Shared network services.

### ARO spoke
- Dedicated ARO network design.
- Cluster-specific subnet requirements.
- Private API and ingress design.
- Controlled outbound connectivity.

### AKS spoke
- Dedicated AKS network design.
- Node subnet and pod networking decisions.
- Private API access.
- Controlled outbound connectivity.

ARO and AKS network requirements must be validated independently before deployment.

## 5. Platform architecture

### Azure Red Hat OpenShift
- Managed OpenShift platform.
- Projects, Routes, Operators and OpenShift RBAC.
- Cluster and workload observability.
- OpenShift-specific security and operational controls.

### Azure Kubernetes Service
- Azure-managed Kubernetes control plane.
- Worker node pools.
- Kubernetes RBAC and network policies.
- Azure identity, networking and monitoring integrations.

## 6. Shared services

- Microsoft Entra ID.
- Azure Key Vault.
- Azure Container Registry.
- Azure Monitor.
- Log Analytics.
- Defender for Cloud.
- Private DNS.

The exact services and SKUs will be selected after requirements and costs are reviewed.

## 7. Infrastructure automation

Terraform will manage infrastructure using reusable modules and separate environment configurations.

Proposed modules:
- Networking.
- Identity.
- Monitoring.
- ARO.
- AKS.

State management, locking, access control and secret handling will be designed before any remote backend is deployed.

## 8. GitOps

Argo CD will reconcile desired Kubernetes configuration from Git repositories.

ARO and AKS will have separate platform configuration paths, with shared application definitions where appropriate.

## 9. Availability and disaster recovery

Initial design:
- Single primary region.
- Zone-aware deployment where supported.
- Documented backup and recovery requirements.
- Recovery objectives to be defined.
- Multi-region expansion considered as a future architecture option.

## 10. Cost governance

All infrastructure choices must include:
- Compute estimates.
- Storage charges.
- Network and data-transfer costs.
- Public IP and gateway charges.
- Monitoring and security service charges.
- Licensing and support considerations.
- Cleanup and resource-retention procedures.

No infrastructure deployment is authorized by this document.
