# ARO HCP managed identities and RBAC

## Identity model

The ARO HCP module creates 13 user-assigned managed identities in the cluster resource group and region:

| Identity key | Purpose |
|---|---|
| `cluster-api-azure` | Creates and manages cluster infrastructure |
| `control-plane` | Reads/updates control-plane infrastructure |
| `cloud-controller-manager` | Azure cloud-provider and load-balancer integration |
| `ingress` | OpenShift ingress integration |
| `disk-csi-driver` | Control-plane disk storage operations |
| `file-csi-driver` | Control-plane file storage operations |
| `image-registry` | Control-plane image registry operations |
| `cloud-network-config` | Network configuration operations |
| `kms` | Access to the customer-managed etcd encryption key |
| `data-plane-disk-csi-driver` | Worker-side disk storage operations |
| `data-plane-file-csi-driver` | Worker-side file storage operations |
| `data-plane-image-registry` | Worker-side image registry operations |
| `service-managed` | ARO HCP service identity for identity/federation operations |

## Role assignment model implemented by Terraform

The module assigns the Microsoft-published service roles using the role definition IDs in the official ARO HCP Bicep example and managed identity guidance.

| Identity | Role | Scope |
|---|---|---|
| Cluster API provider | ARO HCP Cluster API Provider | VNet |
| Control plane | ARO HCP Control Plane Operator | Worker subnet and NSG |
| Cloud controller manager | ARO HCP Cloud Controller Manager | VNet and NSG |
| Ingress | ARO HCP Cluster Ingress Operator | VNet |
| File storage (control plane) | ARO HCP File Storage Operator | VNet and NSG |
| Image registry (control plane) | ARO HCP Image Registry Operator | VNet |
| Network config | ARO HCP Network Operator | VNet |
| KMS | Key Vault Crypto User | Existing Key Vault |
| File storage (data plane) | ARO HCP File Storage Operator | VNet and NSG |
| Image registry (data plane) | ARO HCP Image Registry Operator | VNet |
| Service managed | ARO HCP service role | VNet, worker subnet, integration subnet and NSG |
| Service managed | Reader | Each of the nine control-plane operator identities |
| Service managed | ARO HCP Federated Credential | Each of the three data-plane operator identities |

The disk CSI identities do not receive a separate network role in the Microsoft role matrix. Where a role is assigned at VNet scope, Azure RBAC inheritance also covers child subnets; the module uses explicit subnet scopes where the service role matrix calls for narrower scope.

## Important deployment prerequisites

- Register `Microsoft.RedHatOpenShift`, `Microsoft.Compute`, `Microsoft.Storage` and `Microsoft.Authorization` only after the subscription owner approves provider registration.
- The deploying principal needs the required role-assignment permissions (Contributor plus User Access Administrator, or Owner, at the appropriate scope).
- The custom ARO HCP role definitions must be available in the subscription after service registration.
- The existing Key Vault must use RBAC authorization and contain an RSA 2048 key. The module pins the key version and grants the KMS identity Key Vault Crypto User.
- Verify the official role matrix and role IDs again before deployment; service requirements can change.
- This module does not create the Key Vault, key, private endpoint or DNS zone. Those are deliberate prerequisites, not hidden side effects.

## Least-privilege review

The role assignments are intentionally scoped to the VNet, subnets, NSG, Key Vault or operator identity. Review every role and scope with the subscription owner. The ARO HCP managed identity model is a service prerequisite; do not replace it with a shared subscription-wide Contributor identity.

References:
- https://learn.microsoft.com/en-us/azure/openshift/concepts-managed-identities
- https://learn.microsoft.com/en-us/azure/openshift/howto-create-custom-hosted-cluster
