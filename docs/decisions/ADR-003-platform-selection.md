# ADR-003: ARO and AKS Platform Selection

- Status: Proposed
- Date: 2026-12-05

## Context

The enterprise requires a Kubernetes platform strategy that supports both Red Hat OpenShift workloads and Azure-native Kubernetes workloads.

## Decision

Design two distinct platform environments:

### Azure Red Hat OpenShift

Use ARO for workloads requiring the OpenShift enterprise platform experience, including:

- OpenShift Projects and Routes.
- Operators.
- OpenShift RBAC and security capabilities.
- OpenShift-specific platform operations.

### Azure Kubernetes Service

Use AKS for workloads suited to Azure-managed Kubernetes, including:

- Kubernetes-native application platforms.
- Azure integrations.
- Flexible node-pool configurations.
- Kubernetes ecosystem tooling.

## Shared capabilities

Both platforms will use common architectural principles:

- Central identity and access governance.
- Approved network and security controls.
- Centralized observability.
- Terraform infrastructure automation.
- Argo CD GitOps workflows.

## Rationale

This approach allows the enterprise to support different application and organizational requirements without forcing both platforms into an identical operational model.

## Consequences

- Two platform operating models must be maintained.
- Engineering teams need platform-specific skills.
- Monitoring, security and GitOps standards should be consistent.
- Total cost of ownership must justify operating both platforms.

## Alternatives considered

- Standardize exclusively on ARO.
- Standardize exclusively on AKS.
- Operate both platforms with independent governance.

## References

Microsoft Azure Red Hat OpenShift documentation.
Microsoft Azure Kubernetes Service documentation.
