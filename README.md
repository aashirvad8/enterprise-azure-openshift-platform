# Enterprise Azure OpenShift and AKS Platform

A hands-on enterprise cloud/platform architecture portfolio using Azure, Azure Red Hat OpenShift with Hosted Control Planes (ARO HCP), Azure Kubernetes Service (AKS), Terraform and Argo CD.

The project demonstrates architecture decisions, reusable infrastructure modules, identity/RBAC, network design, GitOps, security controls, observability, operations and cost governance.

## Current implementation status

| Workstream | Status |
|---|---|
| Enterprise landing-zone and platform ADRs | Documented |
| Hub-and-spoke networking | Terraform implemented; tests included |
| ARO HCP delegated integration subnet | Terraform implemented |
| Shared ARO HCP NSG attached to both required subnets | Terraform implemented; test included |
| AKS cluster module | Implemented; opt-in and not deployed |
| ARO HCP cluster module, 13 identities and role assignments | Implemented against the current Microsoft ARM API example; opt-in and not deployed |
| Argo CD AppProject, root Application and demo workload | Implemented; not installed |
| Security baseline and ARO HCP identity matrix | Documented |
| Observability, SRE, backup and DR runbooks | Documented |
| Cost estimate and deployment gates | Documented |
| Azure deployment | **Not deployed** |

## Architecture

The development environment defines:
- Hub VNet: `10.40.0.0/20`
- ARO HCP spoke: `10.40.16.0/20`
- AKS spoke: `10.40.32.0/20`
- Hub-to-spoke VNet peering.
- Dedicated ARO worker and delegated integration subnets.
- A shared ARO HCP NSG associated with both ARO subnets.
- A separate AKS node subnet.

See [architecture overview](docs/architecture/architecture-overview.md), [networking diagram](docs/architecture/networking-diagram.mmd), and [architecture decision records](docs/decisions/).

## Safety and deployment policy

The Terraform development environment defaults to networking-only planning:

- `enable_aks_cluster = false`
- `enable_aro_hcp_cluster = false`

The cluster modules are opt-in. ARO HCP requires an existing Key Vault and pinned RSA 2048 key, service-specific managed identities and role assignments, supported versions, regional availability and sufficient quota. Both cluster modules default to private API access; a working private administrative path and DNS resolution are prerequisites.

**No Azure resources may be created until the cost estimate and resource plan are reviewed and explicit approval is obtained.** Do not run `terraform apply` as part of ordinary validation.

See:
- [Import and push instructions](docs/deployment/import-and-push.md)
- [Deployment preflight and approval gates](docs/deployment/preflight-and-deployment-gates.md)
- [Cost estimate](docs/cost/cost-estimate.md)
- [Security baseline](docs/security/security-baseline.md)

## Prerequisites

- Terraform `>= 1.9.0`
- Azure CLI and an approved subscription context for Azure planning/deployment
- AzureRM provider `~> 4.0`
- AzAPI provider `~> 2.14`
- `kubectl` and Kustomize for Kubernetes/GitOps validation
- Argo CD installed separately through an approved release

## Validate on Windows PowerShell

From the repository root:

```powershell
.\scripts\validate-repo.ps1
```

This formats and checks Terraform files, initializes the development environment without a remote backend, validates configuration, and runs module tests. It does not run `terraform apply`.

To include a read-only Azure-backed plan:

```powershell
.\scripts\validate-repo.ps1 -IncludePlan
```

Review the plan before proceeding. Do not enable either cluster flag until the preflight and cost approval steps are complete.

## GitOps

See [GitOps instructions](gitops/README.md). The repository contains a root Argo CD Application, a scoped AppProject and a small Kustomize demo application. Argo CD itself is not installed by Terraform.

## Repository layout

```text
.
├── docs/
│   ├── architecture/
│   ├── decisions/
│   ├── deployment/
│   ├── cost/
│   ├── operations/
│   ├── portfolio/
│   └── security/
├── gitops/
│   ├── applications/
│   ├── apps/demo-app/
│   └── bootstrap/
├── scripts/
└── terraform/
    ├── environments/dev/
    └── modules/
        ├── aro_hcp/
        ├── aks/
        └── networking/
```

## Lab configuration

Use `terraform/environments/dev/terraform.tfvars.example` as a template. Copy it to a local `terraform.tfvars` and supply only the identifiers needed for your approved lab. The example contains placeholders. Never commit real subscription identifiers, tenant identifiers, credentials, secrets, state files or plan files.

## Limitations

This is a portfolio implementation, not a production-certified landing zone. Terraform configuration and tests must be run in the target workstation/toolchain before any deployment. Service preview/GA status, provider schemas, regional support, quota, pricing, network requirements and role definitions can change; revalidate them before provisioning.
