# Hub and Spoke Network Deployment Script
# This script deploys the hub and spoke network architecture using Bicep

param(
  [Parameter(Mandatory = $true)]
  [string]$ResourceGroupName,

  [Parameter(Mandatory = $false)]
  [string]$Location,

  [Parameter(Mandatory = $false)]
  [ValidateSet("dev", "test", "prod")]
  [string]$Environment = "dev",

  [Parameter(Mandatory = $false)]
  [string]$Project = "hub-spoke",

  [Parameter(Mandatory = $false)]
  [string]$ParametersFile = "hub-spoke-network.parameters.json",

  [Parameter(Mandatory = $false)]
  [switch]$DryRun,

  [Parameter(Mandatory = $false)]
  [switch]$Help
)

# Function to show usage
function Show-Usage {
  Write-Host "Usage: .\deploy-hub-spoke.ps1 [OPTIONS]" -ForegroundColor Cyan
  Write-Host ""
  Write-Host "Parameters:" -ForegroundColor Cyan
  Write-Host "  -ResourceGroupName    Resource group name (required)"
  Write-Host "  -Location             Azure region (default: current location)"
  Write-Host "  -Environment          Environment (dev, test, prod) (default: dev)"
  Write-Host "  -Project              Project name (default: hub-spoke)"
  Write-Host "  -ParametersFile       Parameters file path (default: hub-spoke-network.parameters.json)"
  Write-Host "  -DryRun               Validate template without deploying"
  Write-Host "  -Help                 Show this help message"
  Write-Host ""
  Write-Host "Examples:" -ForegroundColor Cyan
  Write-Host "  .\deploy-hub-spoke.ps1 -ResourceGroupName my-rg -Location eastus"
  Write-Host "  .\deploy-hub-spoke.ps1 -ResourceGroupName my-rg -Environment prod -Project myproject"
  Write-Host "  .\deploy-hub-spoke.ps1 -ResourceGroupName my-rg -ParametersFile custom-parameters.json"
  Write-Host "  .\deploy-hub-spoke.ps1 -ResourceGroupName my-rg -DryRun"
}

# Function to print colored output
function Write-Status {
  param([string]$Message)
  Write-Host "[INFO] $Message" -ForegroundColor Blue
}

function Write-Success {
  param([string]$Message)
  Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
  param([string]$Message)
  Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
  param([string]$Message)
  Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Show help if requested
if ($Help) {
  Show-Usage
  exit 0
}

# Check if Azure PowerShell module is installed
if (-not (Get-Module -ListAvailable -Name Az)) {
  Write-Error "Azure PowerShell module is not installed. Please install it first."
  Write-Host "Install-Module -Name Az -AllowClobber -Force" -ForegroundColor Yellow
  exit 1
}

# Import Azure module
Import-Module Az

# Check if user is logged in
try {
  $context = Get-AzContext
  if (-not $context) {
    Write-Error "You are not logged in to Azure. Please run 'Connect-AzAccount' first."
    exit 1
  }
}
catch {
  Write-Error "You are not logged in to Azure. Please run 'Connect-AzAccount' first."
  exit 1
}

# Get current location if not specified
if (-not $Location) {
  try {
    $rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
    if ($rg) {
      $Location = $rg.Location
    }
    else {
      Write-Error "Location not specified and could not determine from resource group. Please specify location."
      exit 1
    }
  }
  catch {
    Write-Error "Location not specified and could not determine from resource group. Please specify location."
    exit 1
  }
}

# Check if resource group exists
$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
  Write-Warning "Resource group '$ResourceGroupName' does not exist. Creating it..."
  try {
    New-AzResourceGroup -Name $ResourceGroupName -Location $Location
    Write-Success "Resource group '$ResourceGroupName' created successfully"
  }
  catch {
    Write-Error "Failed to create resource group: $($_.Exception.Message)"
    exit 1
  }
}

# Check if template file exists
if (-not (Test-Path "hub-spoke-network.bicep")) {
  Write-Error "Template file 'hub-spoke-network.bicep' not found in current directory"
  exit 1
}

# Check if parameters file exists
if (-not (Test-Path $ParametersFile)) {
  Write-Warning "Parameters file '$ParametersFile' not found. Using default parameters."
  $ParametersFile = $null
}

# Build and validate the Bicep template
Write-Status "Building and validating Bicep template..."
try {
  $buildResult = az bicep build --file hub-spoke-network.bicep 2>&1
  if ($LASTEXITCODE -ne 0) {
    Write-Error "Bicep template validation failed: $buildResult"
    exit 1
  }
  Write-Success "Bicep template validation passed"
}
catch {
  Write-Error "Bicep template validation failed: $($_.Exception.Message)"
  exit 1
}

# Prepare deployment parameters
$deploymentName = "hub-spoke-deployment-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$templateFile = "hub-spoke-network.bicep"

# Prepare parameters object
$parameters = @{
  environment = $Environment
  project     = $Project
}

if ($ParametersFile) {
  Write-Status "Using parameters file: $ParametersFile"
  $templateParameters = @{
    ResourceGroupName     = $ResourceGroupName
    TemplateFile          = $templateFile
    TemplateParameterFile = $ParametersFile
    Name                  = $deploymentName
    Verbose               = $true
  }
}
else {
  Write-Status "Using default parameters"
  $templateParameters = @{
    ResourceGroupName       = $ResourceGroupName
    TemplateFile            = $templateFile
    Name                    = $deploymentName
    TemplateParameterObject = $parameters
    Verbose                 = $true
  }
}

if ($DryRun) {
  Write-Status "Performing dry run (validation only)..."
  try {
    if ($ParametersFile) {
      Test-AzResourceGroupDeployment @templateParameters
    }
    else {
      Test-AzResourceGroupDeployment @templateParameters
    }
    Write-Success "Dry run completed successfully"
  }
  catch {
    Write-Error "Dry run failed: $($_.Exception.Message)"
    exit 1
  }
}
else {
  Write-Status "Starting deployment..."
  Write-Status "Resource Group: $ResourceGroupName"
  Write-Status "Location: $Location"
  Write-Status "Environment: $Environment"
  Write-Status "Project: $Project"
  Write-Status "Deployment Name: $deploymentName"

  try {
    if ($ParametersFile) {
      New-AzResourceGroupDeployment @templateParameters
    }
    else {
      New-AzResourceGroupDeployment @templateParameters
    }

    Write-Success "Deployment completed successfully!"

    # Show outputs
    Write-Status "Deployment outputs:"
    $deployment = Get-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName -Name $deploymentName
    $deployment.Outputs | Format-Table -AutoSize

  }
  catch {
    Write-Error "Deployment failed: $($_.Exception.Message)"
    exit 1
  }
}

Write-Success "Script completed successfully!"
