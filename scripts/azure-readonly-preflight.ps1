[CmdletBinding()]
param(
    [string]$Location = "centralindia"
)

$ErrorActionPreference = "Stop"

Write-Host "This script runs read-only Azure queries only."
Write-Host "Confirm the active subscription before proceeding."
az account show --output table
if ($LASTEXITCODE -ne 0) { throw "Unable to read Azure account context." }

Write-Host "`nAzure CLI version:"
az version
if ($LASTEXITCODE -ne 0) { throw "Unable to read Azure CLI version." }

Write-Host "`nARO extension:"
az extension show --name aro --output table
if ($LASTEXITCODE -ne 0) {
    Write-Warning "ARO CLI extension is not installed. Do not install it without following approved workstation policy."
}

Write-Host "`nARO HCP supported versions in ${Location}:"
az aro hcp get-versions --location $Location --output table
if ($LASTEXITCODE -ne 0) { Write-Warning "Unable to query ARO HCP versions; verify CLI extension, service availability and permissions." }

Write-Host "`nCompute quota:"
az vm list-usage --location $Location --output table
if ($LASTEXITCODE -ne 0) { Write-Warning "Unable to query compute quota." }

Write-Host "`nARO provider registration state:"
az provider show --namespace Microsoft.RedHatOpenShift --query registrationState --output tsv
Write-Host "Compute provider registration state:"
az provider show --namespace Microsoft.Compute --query registrationState --output tsv
Write-Host "Storage provider registration state:"
az provider show --namespace Microsoft.Storage --query registrationState --output tsv
Write-Host "Authorization provider registration state:"
az provider show --namespace Microsoft.Authorization --query registrationState --output tsv

Write-Host "`nNo resources were created or changed by this script."

