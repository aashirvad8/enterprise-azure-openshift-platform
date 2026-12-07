# Deployment preflight and approval gates

## Current safe state

- `enable_aks_cluster` defaults to `false`.
- `enable_aro_hcp_cluster` defaults to `false`.
- The normal development plan is networking-only.
- No Terraform apply has been authorized by this repository.
- ARO HCP is documented by Microsoft as preview in the current service documentation. Recheck the lifecycle status before using it.

## Read-only Azure preflight

Run these commands from PowerShell after signing in to the correct, approved subscription. These commands inspect context and availability; they do not create Azure resources.

```powershell
az account show --output table
az account list --output table

az version

az extension show --name aro --output table

az provider show --namespace Microsoft.RedHatOpenShift --query registrationState --output tsv
az provider show --namespace Microsoft.Compute --query registrationState --output tsv
az provider show --namespace Microsoft.Storage --query registrationState --output tsv
az provider show --namespace Microsoft.Authorization --query registrationState --output tsv

az aro hcp get-versions --location centralindia --output table

az vm list-usage --location centralindia --output table

az vm list-skus --location centralindia --size Standard_D8s_v6 --all --output table
az vm list-skus --location centralindia --size Standard_D4s_v5 --all --output table
```

The Microsoft HCP creation guide currently specifies Azure CLI 2.93.0 or later and at least 20 cores of quota to create and run a cluster. Confirm the quota for the actual VM family; the generic usage listing alone is not proof of sufficient quota.

If a resource provider is not registered, do not register it until the subscription owner approves that change. Provider registration is a subscription-level state change.

## ARO HCP gates

- Confirm HCP is available and supported in Central India at deployment time.
- Confirm the exact supported OpenShift minor and node-pool patch versions using `az aro hcp get-versions`.
- Confirm the selected worker VM size is supported and available in the region.
- Confirm at least 20 cores of quota for the selected VM family.
- Confirm the four required resource providers are registered with approval.
- Confirm the deploying principal has Contributor and User Access Administrator, or Owner, at the required scopes.
- Confirm all 13 operator identities and service role assignments can be created.
- Confirm the existing Key Vault has RBAC authorization enabled and an RSA 2048 key version.
- Confirm private connectivity and DNS resolution to the cluster VNet before using private API visibility.
- Review the immutable API visibility, default ingress visibility, network CIDRs, crypto mode and region settings before cluster creation.

## AKS gates

- Confirm AKS service availability and the desired Kubernetes version in Central India.
- Confirm node VM SKU availability and regional quota.
- Supply the Microsoft Entra security group object IDs for cluster administration.
- Confirm private DNS resolution and a private administrative path to the API endpoint.
- Confirm the selected Azure CNI Overlay pod CIDR and service CIDR do not overlap connected networks.
- Confirm the subscription policy permits the AKS identity and subnet role assignment.

## Terraform workflow

1. Review `terraform/environments/dev/terraform.tfvars.example`.
2. Keep both cluster flags false while validating the network foundation.
3. Run `scripts/validate-repo.ps1`.
4. Review the plan and all resource names, regions, tags and scopes.
5. Complete the cost approval checklist in `docs/cost/cost-estimate.md`.
6. Obtain explicit approval from the subscription owner and the user before changing either cluster flag or running apply.
7. Save the reviewed plan and apply only that reviewed plan during an approved change window.

## Private access dependency

Both cluster modules default to private API access. The current network configuration does not deploy VPN Gateway, ExpressRoute, Bastion, a jump host or a DNS resolver. Do not enable cluster creation until an approved administrator access path and private DNS resolution are available.

## Cleanup

Before deleting anything, inspect the Terraform state and Azure resource inventory. Confirm that no shared services or resources outside this portfolio are in scope. Delete only resources created for this lab, then verify residual disks, public IPs, private endpoints, DNS zones, workspaces, snapshots and managed resource groups. ARO HCP managed resource groups must be cleaned up using the supported service lifecycle, not by manually deleting individual managed resources.
