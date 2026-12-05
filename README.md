# Enterprise Azure OpenShift Platform

## Project objective

Design an enterprise-grade Azure platform supporting both Azure Red Hat OpenShift (ARO) and Azure Kubernetes Service (AKS), using Terraform for infrastructure as code and Argo CD for GitOps.

## Architecture goals

- Establish a governed Azure landing zone.
- Design shared hub-and-spoke networking.
- Support separate ARO and AKS workload platforms.
- Integrate identity, security, monitoring and private connectivity.
- Automate infrastructure using reusable Terraform modules.
- Implement GitOps using Argo CD.
- Document availability, disaster recovery and cost governance.

## Azure lab context

| Setting | Value |
|---|---|
| Subscription name | pge-cloud-azure-xe-cee-lab |
| Subscription ID | 16fd6703-5da2-4494-80bb-b25c7069d104 |
| Tenant ID | 520cf09d-78ff-44ed-a731-abd623e73b09 |
| Subscription state | Enabled |
| Resource group naming | yotest-az-rg-<random-number> |

The subscription context was verified using Azure CLI. Resource permissions, regional availability and quotas must be checked before deployment.

## Deployment policy

No Azure resources may be provisioned until:
1. The resources and dependencies are identified.
2. Expected hourly and monthly charges are reviewed.
3. Storage, networking, IP, licensing and ancillary charges are considered.
4. Cleanup procedures are documented.
5. Explicit approval is obtained.

## Platform strategy

ARO and AKS will share enterprise governance and selected network/security services, but remain separate Kubernetes platforms.

ARO is intended for workloads requiring the Red Hat OpenShift platform experience. AKS is intended for workloads suited to Azure-managed Kubernetes.

## Initial architecture assumptions

- Private Kubernetes API access.
- Controlled application ingress through an approved edge security layer.
- One primary region for the initial design.
- Documented disaster recovery strategy.
- Separate development and production environments.
- Terraform for infrastructure provisioning.
- Argo CD for application and configuration reconciliation.

## Important limitations

This repository represents an architecture and learning portfolio. It does not imply that the infrastructure has been deployed, tested in production or approved by an organization.
