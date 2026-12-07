[CmdletBinding()]
param(
    [switch]$IncludePlan
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$devRoot = Join-Path $repoRoot "terraform\environments\dev"

function Invoke-Terraform {
    param([string[]]$Arguments)

    & terraform @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform command failed: terraform $($Arguments -join ' ')"
    }
}

Write-Host "== Format Terraform files and verify formatting =="
Push-Location $repoRoot
try {
    Invoke-Terraform @("fmt", "-recursive")
    Invoke-Terraform @("fmt", "-check", "-recursive")
}
finally {
    Pop-Location
}

Write-Host "== Initialize dev environment (no backend) =="
Push-Location $devRoot
try {
    Invoke-Terraform @("init", "-backend=false")
    Write-Host "== Validate dev environment =="
    Invoke-Terraform @("validate")

    if ($IncludePlan) {
        Write-Warning "The plan reads the configured Azure subscription but does not create resources."
        Invoke-Terraform @("plan", "-out=dev.tfplan")
    }
}
finally {
    Pop-Location
}

Write-Host "== Run networking module tests =="
$networking = Join-Path $repoRoot "terraform\modules\networking"
Push-Location $networking
try {
    Invoke-Terraform @("init", "-backend=false")
    Invoke-Terraform @("test")
}
finally {
    Pop-Location
}

Write-Host "== Run AKS module tests =="
$aks = Join-Path $repoRoot "terraform\modules\aks"
Push-Location $aks
try {
    Invoke-Terraform @("init", "-backend=false")
    Invoke-Terraform @("test")
}
finally {
    Pop-Location
}

Write-Host "Validation workflow completed. No terraform apply was run."


Write-Host "== Run ARO HCP module tests =="
$aro = Join-Path $repoRoot "terraform\modules\aro_hcp"
Push-Location $aro
try {
    Invoke-Terraform @("init", "-backend=false")
    Invoke-Terraform @("test")
}
finally {
    Pop-Location
}
