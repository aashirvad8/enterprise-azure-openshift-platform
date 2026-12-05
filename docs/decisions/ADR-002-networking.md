# ADR-002: Hub-and-Spoke Network Architecture

- Status: Proposed
- Date: 2026-12-05

## Context

ARO and AKS require secure network connectivity, controlled ingress and egress, private service access and integration with enterprise services.

## Decision

Adopt a hub-and-spoke network architecture.

### Hub responsibilities

- Centralized connectivity.
- Firewall and traffic inspection.
- Hybrid connectivity where required.
- Private DNS.
- Shared network services.

### Spoke responsibilities

- Dedicated ARO network.
- Dedicated AKS network.
- Workload-specific subnet segmentation.
- Platform-specific network security controls.

## Rationale

- Centralized network governance.
- Better workload isolation.
- Reusable network services.
- Consistent security enforcement.
- Easier integration with enterprise environments.

## Consequences

- Requires non-overlapping IP address planning.
- Firewall, gateway and DNS services introduce costs.
- ARO and AKS network requirements must be validated independently.
- Routing, DNS and outbound connectivity require careful design.

## Alternatives considered

- Flat network.
- Independent networking for every workload without a shared hub.

## References

Microsoft Azure hub-and-spoke network architecture.
