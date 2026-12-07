# ADR-005: Identity, Network Security and Observability Baseline

- Status: Proposed
- Date: 2026-12-06

## Context

The platform must use least-privilege identity, private control-plane access, workload segmentation, central telemetry and tested recovery procedures across ARO HCP and AKS.

## Decision

- Use Microsoft Entra ID groups and Azure RBAC for AKS administration.
- Use managed identities and workload identity federation instead of static credentials where supported.
- Implement ARO HCP's operator-specific managed identity model and scoped service roles.
- Prefer private Kubernetes API access and private application ingress unless a reviewed use case requires public exposure.
- Use Cilium/NetworkPolicy for workload segmentation.
- Centralize Azure activity, Kubernetes control-plane and workload telemetry.
- Define service-level indicators, alert ownership, backup and restore tests, upgrade runbooks and DR objectives.

## Rationale

- Reduces long-lived credential exposure.
- Makes permissions auditable and scoped to service responsibilities.
- Reduces direct public exposure of Kubernetes APIs.
- Provides visibility across infrastructure, platform and workload layers.
- Makes recovery and operational ownership explicit.

## Consequences

- Private clusters require DNS and an approved administrator connectivity path.
- ARO HCP requires 13 managed identities and multiple scoped role assignments.
- Telemetry ingestion and retention introduce ongoing costs.
- Network policies require application communication dependencies to be understood.
- Backup and DR require application-level validation and periodic exercises.

## Alternatives considered

- Shared subscription-wide Contributor identities.
- Public Kubernetes APIs without restricted source ranges.
- Unrestricted pod-to-pod network access.
- Cluster-local logs without central retention.
- Relying on managed control planes as a substitute for application backup.

## Implementation constraints

- The repository is not a compliance certification.
- Defender, Sentinel, firewall, gateway and monitoring SKUs are not provisioned in this lab baseline.
- SLO targets must be agreed with application owners.
- No deployment is authorized until cost, access and operational prerequisites are approved.
