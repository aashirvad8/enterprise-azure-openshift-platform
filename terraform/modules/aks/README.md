# AKS cluster module

Creates an AKS cluster with:
- Private API endpoint and AKS-managed private DNS zone.
- User-assigned cluster identity with Network Contributor on the existing node subnet.
- Microsoft Entra group-based Azure RBAC; local accounts disabled.
- Azure CNI Overlay with Cilium.
- OIDC issuer and Microsoft Entra Workload Identity.
- Azure Policy add-on.
- Patch-level Kubernetes auto-upgrade and NodeImage OS upgrade channel.
- A tainted system node pool and a separate application/user node pool.
- Free AKS control-plane tier for development.

## Inputs required

- Existing resource group and node subnet.
- At least one Microsoft Entra security group object ID for cluster administrators.

The module uses `loadBalancer` outbound routing. This provides outbound connectivity but is not centralized firewall inspection. A production design should select and implement its approved egress architecture before creating the cluster.

Private API access requires private DNS resolution and a connected management path. Do not deploy a private cluster from an administrator workstation that cannot reach the private API endpoint.

## Cost

The Free tier removes the AKS control-plane fee, not the cost of worker VMs, managed disks, load balancer/public IP resources, data transfer, monitoring or security services.

The module is opt-in from the dev root; `enable_aks_cluster` defaults to false.
