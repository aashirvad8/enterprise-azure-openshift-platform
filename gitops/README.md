# GitOps structure

The `bootstrap/root-app.yaml` is the one-time Argo CD entry point. It watches `gitops/applications`, which contains the platform AppProject and workload Applications.

## Bootstrap

1. Connect `kubectl` to the target cluster through its approved private network path.
2. Install Argo CD using the official upstream installation manifest or an approved enterprise distribution.
3. Apply `bootstrap/root-app.yaml`.
4. Review the Argo CD Applications and sync status.

The repository intentionally does not vendor the upstream Argo CD installation manifest. Pin and review an approved Argo CD release before installing it.

## Repository layout

- `applications/`: AppProjects and Argo CD Application objects.
- `apps/demo-app/base/`: reusable Kubernetes application resources.
- `apps/demo-app/overlays/dev/`: development-specific Kustomize overlay.
- `bootstrap/`: initial root Application.

## Promotion model

Use separate overlays and reviewed pull requests for dev, test and production. Production promotion should use protected branches, required reviews, image scanning and an approved change window.

## Security

- Do not commit kubeconfig files, tokens, pull secrets, certificates or application secrets.
- Use short-lived workload identity or an approved secret-management integration.
- Keep cluster-scoped resources out of workload AppProjects unless explicitly required.
- Review sync pruning and self-healing behavior before connecting production clusters.
