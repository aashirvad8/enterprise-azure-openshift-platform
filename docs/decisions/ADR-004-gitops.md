# ADR-004: GitOps Delivery with Argo CD

- Status: Proposed
- Date: 2026-12-06

## Context

The platform needs repeatable application delivery across ARO HCP and AKS, with configuration history, drift detection, promotion controls and separation between platform and application ownership.

## Decision

Use Argo CD as the pull-based GitOps controller.

- Store desired application configuration in Git.
- Use a root Application to discover child Applications from the repository.
- Restrict workload Applications through an AppProject.
- Use Kustomize base/overlay structure for environment-specific differences.
- Keep cluster-specific bootstrap and platform configuration separate from application manifests.
- Require protected branches and reviewed changes for production promotion.

## Rationale

- Git provides a versioned source of truth.
- Argo CD continuously compares live state with desired state.
- Pull-based reconciliation reduces the need for CI systems to hold direct cluster credentials.
- AppProjects restrict repository, destination and resource scope.
- Kustomize overlays allow reuse without embedding environment-specific values in the base.

## Consequences

- Argo CD availability and permissions become part of the platform operating model.
- Repository access and branch protection must be governed.
- Automated pruning and self-healing require careful production review.
- Secrets require a separate secure delivery mechanism; Git must not contain secret values.
- A bootstrap process is needed to install Argo CD before it can reconcile its own Applications.

## Alternatives considered

- CI pipeline pushes manifests directly to clusters.
- Flux CD.
- Manual `kubectl apply` operations.

## Implementation constraints

- Argo CD is not installed by Terraform.
- The sample Application and AppProject are portfolio examples, not a production authorization boundary.
- Production requires approved release pinning, SSO/RBAC, notifications, HA and repository controls.
