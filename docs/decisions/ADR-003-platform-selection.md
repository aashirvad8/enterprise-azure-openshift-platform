# ADR-003: ARO and AKS Platform Selection

- Status: Proposed
- Date: 2026-12-06

## Context

The enterprise requires a Kubernetes platform strategy that supports
both Red Hat OpenShift workloads and Azure-native Kubernetes workloads.

The architecture must support enterprise security, platform governance,
automation, observability, scalability and operational consistency.

Azure Red Hat OpenShift offers two architecture models:
- Hosted Control Planes (HCP).
- Standard architecture.

## Decision

Adopt the following platform strategy:

- Primary OpenShift platform: Azure Red Hat OpenShift Hosted Control Planes.
- Alternative OpenShift platform: Standard Azure Red Hat OpenShift.
- Additional Kubernetes platform: Azure Kubernetes Service.

ARO HCP is the primary architecture for this portfolio.
Standard ARO remains a documented alternative for organizations
whose requirements justify its infrastructure model.

### Primary platform: ARO Hosted Control Planes

Use ARO HCP for workloads requiring the OpenShift enterprise platform
experience, including:

- OpenShift Projects and Routes.
- OpenShift Operators.
- OpenShift RBAC and security capabilities.
- OpenShift application lifecycle management.
- OpenShift-specific platform operations.

Architecture characteristics:

- Microsoft and Red Hat host and manage the control plane.
- Worker nodes run in the customer Azure subscription.
- Customer networking includes worker and dedicated VNet
  integration subnets.
- Control-plane and worker lifecycle management are decoupled.
- The customer remains responsible for workload configuration,
  application data protection and its Azure network connectivity.

### Alternative platform: Standard ARO

Retain standard ARO as an alternative where requirements justify
a customer-subscription-hosted control-plane architecture.

Characteristics:

- Three dedicated control-plane nodes.
- Worker nodes in the customer subscription.
- Separate control-plane and worker subnets.
- Managed service operations by Microsoft and Red Hat.

Selection of standard ARO requires a separate architecture review
and updated cost and network assessment.

### Additional platform: Azure Kubernetes Service

Use AKS for workloads suited to Azure-managed Kubernetes, including:

- Kubernetes-native application platforms.
- Azure integrations.
- Flexible node-pool configurations.
- Kubernetes ecosystem tooling.

AKS will have a separate network spoke and platform-specific
security and operational configuration.

## Shared capabilities

Both platforms will follow common enterprise principles:

- Central identity and access governance.
- Approved network and security controls.
- Centralized observability.
- Terraform infrastructure automation.
- Argo CD GitOps workflows.
- Consistent tagging and resource governance.
- Documented backup, recovery and disaster-recovery strategies.

Platform-specific implementation requirements will remain separate.

## Rationale

ARO HCP is selected as the primary OpenShift architecture because:

- It separates the control plane from customer-managed worker
  infrastructure.
- It reduces the customer-subscription control-plane infrastructure
  footprint.
- It supports independent control-plane and worker lifecycle
  management.
- It provides an opportunity to demonstrate modern OpenShift
  platform architecture and Azure networking expertise.

Standard ARO remains an alternative for requirements that favor
its traditional infrastructure model.

AKS provides a complementary platform for Azure-native Kubernetes
workloads without requiring every workload to use OpenShift.

## Consequences

- HCP networking, identity and managed-service prerequisites
  must be understood and implemented correctly.
- ARO HCP and AKS require separate platform-specific network designs.
- Two Kubernetes platform operating models must be maintained.
- Engineering teams need platform-specific skills.
- Monitoring, security, GitOps and governance standards should
  be consistent.
- Total cost of ownership must justify operating both platforms.
- HCP service lifecycle, regional availability, quotas and
  supported capabilities must be verified before deployment.
- Application backup and disaster recovery remain explicit
  architecture responsibilities.

## Alternatives considered

- Standardize exclusively on standard ARO.
- Standardize exclusively on ARO HCP.
- Standardize exclusively on AKS.
- Operate standard ARO and AKS as the primary platforms.
- Operate ARO HCP and AKS with separate governance and networking.

## Implementation constraints

- This ADR records a proposed architecture decision for the portfolio.
- No Azure resources are authorized for creation by this decision.
- Infrastructure provisioning requires a separate cost assessment
  and explicit approval.
- Product availability, regional support, service lifecycle,
  quotas and current technical requirements must be revalidated
  before deployment.

## References

- Microsoft: Standard and HCP architecture comparison
  https://learn.microsoft.com/en-us/azure/openshift/concepts-classic-hosted-control-planes-comparison

- Microsoft: HCP service definition
  https://learn.microsoft.com/en-us/azure/openshift/openshift-hosted-service-definition

- Microsoft: Standard ARO service definition
  https://learn.microsoft.com/en-us/azure/openshift/openshift-service-definitions

- Microsoft: Azure Kubernetes Service documentation
  https://learn.microsoft.com/en-us/azure/aks/
