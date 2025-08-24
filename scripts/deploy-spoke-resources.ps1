#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Deploy spoke resources for hub-spoke network architecture assessment.

.DESCRIPTION
    This script deploys low-cost and free tier resources to the spokes for security assessment purposes.
    Resources include storage accounts, B1s VMs, SQL databases, web apps, and more.

.PARAMETER ResourceGroupName
    The name of the resource group where resources will be deployed.

.PARAMETER Location
    The Azure region where resources will be deployed.

.PARAMETER Environment
    The environment name (dev, test, prod).

.PARAMETER AdminPassword
    The admin password for VMs and SQL servers.

.EXAMPLE
    .\deploy-spoke-resources.ps1 -ResourceGroupName "rg-hub-spoke-dev" -Location "eastus" -Environment "dev" -AdminPassword "P@ssw0rd123!"
#>

param(
  [Parameter(Mandatory = $true)]
  [string]$ResourceGroupName,

  [Parameter(Mandatory = $false)]
  [string]$Location = "eastus",

  [Parameter(Mandatory = $false)]
  [string]$Environment = "dev",

  [Parameter(Mandatory = $true)]
  [string]$AdminPassword
)

# Set error action preference
$ErrorActionPreference = "Stop"

Write-Host "Starting spoke resources deployment..." -ForegroundColor Green

# Check if resource group exists
$resourceGroup = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $resourceGroup) {
  Write-Error "Resource group '$ResourceGroupName' does not exist. Please create it first or deploy the hub-spoke network first."
  exit 1
}

# Check if hub-spoke network is deployed
$hubVNet = Get-AzVirtualNetwork -ResourceGroupName $ResourceGroupName -Name "vnet-hub-$Environment" -ErrorAction SilentlyContinue
$spoke1VNet = Get-AzVirtualNetwork -ResourceGroupName $ResourceGroupName -Name "vnet-spoke1-$Environment" -ErrorAction SilentlyContinue
$spoke2VNet = Get-AzVirtualNetwork -ResourceGroupName $ResourceGroupName -Name "vnet-spoke2-$Environment" -ErrorAction SilentlyContinue

if (-not $hubVNet -or -not $spoke1VNet -or -not $spoke2VNet) {
  Write-Error "Hub-spoke network is not fully deployed. Please deploy the hub-spoke network first."
  exit 1
}

Write-Host "Hub-spoke network found. Proceeding with spoke resources deployment..." -ForegroundColor Yellow

# Create parameters object
$parameters = @{
  location             = $Location
  environment          = $Environment
  project              = "hub-spoke"
  adminUsername        = "azureuser"
  adminPassword        = $AdminPassword
  spoke1VNetName       = "vnet-spoke1-$Environment"
  spoke2VNetName       = "vnet-spoke2-$Environment"
  spoke1AppSubnetName  = "ApplicationSubnet"
  spoke1DataSubnetName = "DataSubnet"
  spoke2AppSubnetName  = "ApplicationSubnet"
  spoke2DataSubnetName = "DataSubnet"
}

# Deploy spoke resources
Write-Host "Deploying spoke resources..." -ForegroundColor Yellow

$deploymentName = "spoke-resources-deployment-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

try {
  $deployment = New-AzResourceGroupDeployment `
    -ResourceGroupName $ResourceGroupName `
    -TemplateFile "spoke-resources.bicep" `
    -TemplateParameterObject $parameters `
    -Name $deploymentName `
    -Verbose

  Write-Host "Spoke resources deployment completed successfully!" -ForegroundColor Green

  # Display outputs
  Write-Host "`nDeployment Outputs:" -ForegroundColor Cyan
  Write-Host "Spoke 1 Storage Account: $($deployment.Outputs.spoke1StorageAccountName.Value)" -ForegroundColor White
  Write-Host "Spoke 2 Storage Account: $($deployment.Outputs.spoke2StorageAccountName.Value)" -ForegroundColor White
  Write-Host "Spoke 1 VM: $($deployment.Outputs.spoke1VmName.Value)" -ForegroundColor White
  Write-Host "Spoke 2 VM: $($deployment.Outputs.spoke2VmName.Value)" -ForegroundColor White
  Write-Host "Spoke 1 VM Public IP: $($deployment.Outputs.spoke1VmPublicIp.Value)" -ForegroundColor White
  Write-Host "Spoke 2 VM Public IP: $($deployment.Outputs.spoke2VmPublicIp.Value)" -ForegroundColor White
  Write-Host "Spoke 1 Web App: $($deployment.Outputs.spoke1WebAppName.Value)" -ForegroundColor White
  Write-Host "Spoke 2 Web App: $($deployment.Outputs.spoke2WebAppName.Value)" -ForegroundColor White
  Write-Host "Spoke 1 Container Registry: $($deployment.Outputs.spoke1AcrName.Value)" -ForegroundColor White
  Write-Host "Spoke 2 Container Registry: $($deployment.Outputs.spoke2AcrName.Value)" -ForegroundColor White
  Write-Host "Spoke 1 Key Vault: $($deployment.Outputs.spoke1KeyVaultName.Value)" -ForegroundColor White
  Write-Host "Spoke 2 Key Vault: $($deployment.Outputs.spoke2KeyVaultName.Value)" -ForegroundColor White

  Write-Host "`nAssessment Resources Deployed:" -ForegroundColor Cyan
  Write-Host "- 2 Storage Accounts (with intentionally weak security)" -ForegroundColor White
  Write-Host "- 2 B1s VMs (Ubuntu 22.04 LTS)" -ForegroundColor White
  Write-Host "- 2 Web Apps (Free tier)" -ForegroundColor White
  Write-Host "- 2 Container Registries (Basic tier)" -ForegroundColor White
  Write-Host "- 2 Key Vaults (Standard tier)" -ForegroundColor White

  Write-Host "`nSecurity Issues Intentionally Introduced for Assessment:" -ForegroundColor Yellow
  Write-Host "- Storage accounts have public blob access enabled" -ForegroundColor White
  Write-Host "- Storage accounts allow all network access" -ForegroundColor White
  Write-Host "- Storage accounts use weak TLS version (1.0)" -ForegroundColor White
  Write-Host "- Key Vaults have RBAC disabled" -ForegroundColor White
  Write-Host "- Key Vaults have soft delete disabled" -ForegroundColor White
  Write-Host "- Key Vaults have permissive network ACLs" -ForegroundColor White
  Write-Host "- Container registries have admin user enabled" -ForegroundColor White
  Write-Host "- Container registries have public network access enabled" -ForegroundColor White

}
catch {
  Write-Error "Deployment failed: $($_.Exception.Message)"
  exit 1
}

Write-Host "`nDeployment completed successfully!" -ForegroundColor Green
