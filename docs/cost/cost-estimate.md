# Development platform cost estimate and assumptions

**Estimate date:** 6 December 2026  
**Region:** Central India (`centralindia`)  
**Currency:** INR where a sourced INR figure is available; USD where Microsoft publishes the component rate in USD.  
**Status:** Planning estimate only — not an Azure quote.

## 1. Current networking-only plan

The default Terraform configuration plans the resource group, three VNets, subnets, four VNet peerings, one ARO HCP NSG and its subnet associations.

- VNets, subnets and NSGs do not create continuously running VM compute.
- VNet peering can incur data-transfer charges when traffic crosses peered VNets.
- No Azure Firewall, NAT Gateway, VPN Gateway, ExpressRoute, Bastion, public IP, cluster, VM or Log Analytics workspace is currently deployed by this project.
- Therefore the networking-only foundation has no Kubernetes worker compute or OpenShift licensing cost, but data transfer and any later-added services remain chargeable.

## 2. AKS development scenario

The AKS module defaults to two `Standard_D4s_v5` Linux system nodes plus one `Standard_D4s_v5` application/user node, with the AKS Free tier control plane.

| Component | Planning quantity | Indicative monthly amount |
|---|---:|---:|
| Linux `Standard_D4s_v5` worker VMs (2 system + 1 user node) | 3 × 730 hours | ₹42,126 |
| AKS Free tier control plane | 1 cluster | ₹0 control-plane fee |
| Managed OS disks | 2 disks | Not included; price by selected disk SKU/size |
| Load balancer, public IP and data transfer | Depends on endpoints/traffic | Not included |
| Log Analytics / monitoring | Depends on ingestion and retention | Not included |
| Key Vault, private DNS and private connectivity | Depends on chosen design | Not included |

The VM estimate uses an independently published Central India retail-price snapshot of ₹14,042 per month for one Linux `Standard_D4s_v5` at 730 hours. It is not an enterprise agreement quote. Validate the live rate with the Azure Pricing Calculator or Retail Prices API before approval.

**AKS compute-only planning subtotal: approximately ₹42,126/month**, before disks, network, monitoring, tax and any support/SLA tier. The AKS module uses the Free tier unless changed; this is suitable for development only and does not provide the Standard-tier API server SLA.

## 3. ARO HCP development scenario

ARO HCP charges for worker VM infrastructure, OpenShift worker-core licensing and a per-cluster hosted-control-plane management component.

The current Microsoft pricing page displays the OpenShift license at **US$0.171 per hour per 4 worker vCPUs**. Example formula:

`Monthly OpenShift license = 0.171 × (worker vCPU ÷ 4) × 730`

For illustration, 16 worker vCPUs would produce an OpenShift license component of approximately **US$499.32/month**. This is only the license component; worker VM compute, disks, networking, load balancer, data transfer and the hosted-control-plane management fee are additional.

The Microsoft pricing page renders the HCP cluster-management fee as `$-` in the available public view, so this estimate does not invent a numeric amount for it. The VM size and regional rate must also be checked against the supported ARO HCP VM-size list and Azure calculator.

ARO HCP requires at least 20 cores of quota to create and run a cluster. Quota is not a price, and the quota must be verified for the selected VM family before deployment.

## 4. Enterprise network options — not in the current Terraform plan

| Optional service | Cost driver | Current status |
|---|---|---|
| Azure Firewall | Deployment hours, data processed, availability-zone/SKU choice | Not deployed |
| NAT Gateway | Gateway hours, data processed, public IP | Not deployed |
| VPN Gateway | Gateway SKU and hours, data transfer | Not deployed |
| ExpressRoute | Circuit/provider, port speed, gateway and data transfer | Not deployed |
| Bastion | Deployment hours and data transfer | Not deployed |
| Private Endpoints | Endpoint hours and data processed | Not deployed |
| Private DNS | Hosted zones and query volume | Not deployed |

These services can dominate the cost of a small lab. Do not add them without an architecture need and a separate estimate.

## 5. Cost controls

- Keep `enable_aks_cluster=false` and `enable_aro_hcp_cluster=false` until the cost review is approved.
- Use the AKS Free tier for a development lab; do not represent it as an SLA-backed production tier.
- Start with the smallest supported node count and size that meets the workload and service requirements.
- Use budgets and alerts; budgets notify but do not automatically stop resources.
- Delete the cluster and its dependent resources when the lab is finished, following the documented cleanup sequence.
- Confirm whether managed disks, public IPs, private endpoints, snapshots, Log Analytics workspaces and resource groups remain after cluster deletion.
- Do not use reservations or savings plans for a short-lived lab.

## 6. Approval checklist

Before any `terraform apply`:

- [ ] Confirm subscription owner and corporate lab policy approval.
- [ ] Confirm region, service preview/GA status, supported VM sizes and quota.
- [ ] Confirm AKS/ARO node count, VM SKU and hours per month.
- [ ] Price worker VMs, disks, OpenShift license and HCP management fee.
- [ ] Price load balancers, public IPs, peering traffic, DNS and data transfer.
- [ ] Price Key Vault, private endpoints, monitoring ingestion and retention.
- [ ] Price optional firewall, NAT, VPN/ExpressRoute or Bastion.
- [ ] Add applicable currency conversion, enterprise discounts and GST.
- [ ] Review cleanup steps and expected residual charges.
- [ ] Obtain explicit approval of the final estimate and plan.

## Sources

- Microsoft Azure Red Hat OpenShift pricing: https://azure.microsoft.com/en-us/pricing/details/openshift/
- Microsoft AKS pricing: https://azure.microsoft.com/en-us/pricing/details/kubernetes-service/
- Microsoft Azure Pricing Calculator: https://azure.microsoft.com/en-us/pricing/calculator/
- Azure Retail Prices API: https://prices.azure.com/api/retail/prices
- Indicative Central India D4s v5 rate snapshot: https://www.epifive.com/azure/vm-pricing/standard-d4s-v5
- ARO HCP quota and prerequisites: https://learn.microsoft.com/en-us/azure/openshift/howto-create-custom-hosted-cluster
