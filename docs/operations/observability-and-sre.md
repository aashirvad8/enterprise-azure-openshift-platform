# Observability and SRE operating model

## Telemetry model

| Layer | Signals | Destination / integration |
|---|---|---|
| Azure subscription | Activity Log, resource health, service health | Azure Monitor / approved SIEM |
| Network | VNet/NSG flow evidence where enabled, DNS resolution, connectivity probes | Network monitoring and Log Analytics |
| AKS | API server audit/control-plane logs, node/pod metrics, container logs | Azure Monitor and Container Insights / managed Prometheus |
| ARO HCP | OpenShift monitoring, cluster alerts, worker/node metrics, application telemetry | OpenShift monitoring plus approved Azure/SIEM integrations |
| Applications | RED metrics (rate, errors, duration), traces, structured logs | OpenTelemetry-compatible backend |
| GitOps | Argo CD sync/health status, failed reconciliations, drift | Argo CD notifications and central alerting |

Enable only the diagnostic categories and retention that have an owner and a use case. Log ingestion and retention are billable and must be included in the cost review.

## Initial SLI/SLO candidates

These are proposed targets for discussion, not measured commitments.

- Availability: successful synthetic requests divided by total valid synthetic requests.
- Latency: p95 and p99 request duration for critical routes.
- Error rate: 5xx responses divided by total requests.
- Deployment health: successful production reconciliations divided by total Argo CD reconciliations.
- Recovery: restore test completion against the agreed RTO/RPO.

Application owners must approve the target values and measurement windows before they are treated as SLOs.

## Alert design

Create actionable alerts for:
- Node NotReady, node pressure and unschedulable workloads.
- Deployment unavailable replicas and repeated restarts.
- Persistent-volume capacity and mount failures.
- API server latency/errors and authentication failures.
- Argo CD OutOfSync/Degraded state beyond the agreed window.
- Certificate expiry, Key Vault access failures and identity federation failures.
- Network DNS failures and private endpoint/connectivity failures.
- Budget threshold and unexpected resource creation.

Every alert needs a severity, runbook, owner, escalation route and suppression policy.

## Routine operations

### Daily
- Review cluster health, node conditions, workload availability and Argo CD health.
- Review security alerts, failed authentication and suspicious network events.
- Review budget and consumption anomalies.

### Weekly
- Review pending Kubernetes and node image upgrades.
- Review failed GitOps syncs, drift and open security findings.
- Check capacity, autoscaling limits and persistent-volume utilization.

### Monthly
- Review RBAC and privileged role assignments.
- Review Key Vault access, key rotation schedule and secret expiry.
- Review retention, ingestion costs, backup success and restore evidence.
- Review platform versions and vendor lifecycle notices.

## Upgrade runbook

1. Read the ARO/AKS release notes and supported-version matrix.
2. Check API deprecations and add-on compatibility.
3. Confirm backup and restore readiness.
4. Test in the non-production environment.
5. Drain and upgrade node pools using the supported service workflow.
6. Validate DNS, ingress, storage, workload identity, network policy and telemetry.
7. Observe error rate and latency before declaring completion.
8. Record the version, change, validation and rollback/mitigation decision.

Do not assume an in-place rollback is available for a managed Kubernetes upgrade. Prepare a forward-fix or restore strategy.

## Backup and disaster recovery

- Back up application data and persistent volumes using a supported, application-consistent mechanism.
- Store backup copies outside the cluster failure domain and protect them from accidental deletion.
- Document namespace/application manifests in Git; Git is not a backup for persistent application data.
- Test restoration into a clean namespace or recovery cluster.
- Define RTO/RPO per application, not just per cluster.
- A managed control plane does not remove the customer's responsibility for application data protection.
- Test DNS, ingress, identity, private connectivity and secrets recovery as part of DR exercises.

## Incident response checklist

1. Confirm impact and affected applications/platform.
2. Check Azure Service Health and resource health.
3. Check nodes, events, pods, endpoints, DNS and storage.
4. Check recent GitOps and infrastructure changes.
5. Check identity/RBAC and Key Vault access.
6. Mitigate using the approved runbook; preserve logs and events.
7. Communicate impact, owner and next update.
8. Complete root-cause analysis and tracked corrective actions.
