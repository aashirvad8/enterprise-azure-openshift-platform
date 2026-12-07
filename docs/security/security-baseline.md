# Security baseline

This is a lab baseline, not a compliance certification. Confirm organizational policies and service-specific requirements before deployment.

## Identity and access

- Use Microsoft Entra security groups for human Kubernetes access; avoid individual permanent cluster-admin assignments.
- AKS uses Azure RBAC for Kubernetes authorization, local accounts disabled, a user-assigned control-plane identity, and a subnet-scoped Network Contributor assignment.
- Enable OIDC and Microsoft Entra Workload Identity for pod-to-Azure access. Do not use long-lived client secrets in workloads.
- ARO HCP uses 13 separate user-assigned identities: nine control-plane operator identities, three data-plane operator identities and one service-managed identity.
- Scope each ARO HCP role assignment to the network resource or identity that requires it. Review the role matrix in [ARO HCP identity and RBAC](aro-hcp-identity-rbac.md).
- Use PIM and time-bound elevation for human subscription-level administrative roles where available.

## Network controls

- Prefer private Kubernetes API endpoints.
- Keep application Services as `ClusterIP` unless a documented ingress requirement exists.
- Use a controlled ingress layer and WAF for public applications.
- Use Kubernetes NetworkPolicy/Cilium policies to restrict east-west traffic.
- Treat VNet peering as connectivity only. It does not provide firewall inspection or centralized egress.
- Validate ARO HCP required NSG flows before cluster creation.
- Do not add broad `0.0.0.0/0` API allowlists or public endpoints for convenience.

## Secrets and encryption

- Store Terraform secrets outside source control. Prefer managed identity and environment-specific secret injection.
- Store application secrets in Azure Key Vault and expose them through an approved CSI or external-secrets integration.
- Do not commit kubeconfig files, pull secrets, service-principal JSON, certificates, private keys or `.env` files.
- ARO HCP requires customer-managed etcd encryption. The module expects an existing Key Vault and pinned RSA 2048 key version.
- Protect Key Vault with RBAC, soft delete and purge protection. Private endpoint and private DNS should be evaluated for the target security boundary.

## Supply chain and workloads

- Pin production container images by digest and scan images before promotion.
- Use non-root containers, read-only root filesystems, dropped Linux capabilities, resource requests/limits and seccomp.
- Use protected branches, code review, signed commits where required, and required CI validation.
- Restrict Argo CD Projects to approved repositories, namespaces and resource kinds.
- Review Argo CD pruning/self-healing permissions before enabling them in production.

## Terraform and Azure governance

- The repository currently uses local Terraform state for the lab. Do not use local state for shared or production deployments.
- Before production, configure an approved remote backend with locking, encryption, access control, recovery and state access auditing.
- Never commit `.tfstate`, plan files, `terraform.tfvars`, provider credentials or secret values.
- Apply Azure Policy, tagging, budget alerts and least-privilege RBAC through the organization-approved landing zone.
- Require a reviewed plan and explicit change approval before `terraform apply`.

## Logging and response

- Centralize Azure activity logs and Kubernetes control-plane/workload telemetry.
- Define alert ownership and an incident escalation path.
- Protect log workspaces and audit data from unauthorized deletion.
- Review Defender for Cloud, Microsoft Sentinel and retention requirements against actual licensing and cost.
