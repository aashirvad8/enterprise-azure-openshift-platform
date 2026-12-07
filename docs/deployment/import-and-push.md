# Import the completed portfolio update into the existing Git repository

This ZIP is an overlay of project files. It does not contain `.git`, Terraform state, Terraform plans, local provider caches or workstation credentials.

## 1. Extract the ZIP

Extract `enterprise-azure-openshift-platform-complete.zip` to a temporary folder, for example:

`$env:USERPROFILE\Desktop\platform-update`

The extracted folder should contain `README.md`, `terraform`, `docs`, `gitops` and `scripts` at its top level.

## 2. Copy the update into the existing repository

Run in PowerShell:

```powershell
$repo = "C:\Users\Avyukt\enterprise-azure-openshift-platform"
$source = "$env:USERPROFILE\Desktop\platform-update"

robocopy $source $repo /E /COPY:DAT /R:2 /W:1 `
  /XD .git .terraform `
  /XF *.tfvars *.tfvars.json *.tfstate *.tfstate.* *.tfplan *.plan `
      *.pem *.key *.pfx *.p12 *.secret *pull-secret* kubeconfig* .env

if ($LASTEXITCODE -ge 8) {
    throw "Robocopy failed. Review the output before continuing."
}
```

This overlays the new project files without deleting the existing `.git` directory or local Terraform state/cache directories. It deliberately skips local `terraform.tfvars` and other workstation-only files.

## 3. Validate locally

```powershell
Set-Location $repo

git status --short
terraform fmt -recursive
.\scripts\validate-repo.ps1
```

The validation script runs `terraform init -backend=false`, `terraform validate` and the module tests. It does not run `terraform apply`.

For a read-only Azure-backed plan after checking the active subscription:

```powershell
.\scripts\validate-repo.ps1 -IncludePlan
```

Review the full plan. Both Kubernetes cluster flags default to `false`.

## 4. Review and push

```powershell
git diff --check
git diff --stat
git status --short
```

Review the changes before committing:

```powershell
git add .
git commit -m "Complete Azure Kubernetes platform portfolio implementation"
git push origin main
```

Do not commit local `terraform.tfvars`, state files, plan files, credentials or kubeconfig files.

## Important

Do not run `terraform apply` as part of this import. Any Azure deployment requires the preflight checks, a complete cost estimate, subscription-owner approval and explicit deployment approval.
