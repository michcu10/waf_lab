#!/bin/bash

# Deploy spoke resources for hub-spoke network architecture assessment.
# This script deploys low-cost and free tier resources to the spokes for security assessment purposes.
# Resources include storage accounts, B1s VMs, SQL databases, web apps, and more.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${CYAN}[HEADER]${NC} $1"
}

print_output() {
    echo -e "${WHITE}$1${NC}"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 -g <resource-group> -l <location> -e <environment> -p <admin-password>"
    echo ""
    echo "Parameters:"
    echo "  -g    Resource group name (required)"
    echo "  -l    Azure region (default: eastus)"
    echo "  -e    Environment name (default: dev)"
    echo "  -p    Admin password for VMs and SQL servers (required)"
    echo ""
    echo "Example:"
    echo "  $0 -g rg-hub-spoke-dev -l eastus -e dev -p 'P@ssw0rd123!'"
    exit 1
}

# Parse command line arguments
while getopts "g:l:e:p:h" opt; do
    case $opt in
        g) RESOURCE_GROUP="$OPTARG" ;;
        l) LOCATION="$OPTARG" ;;
        e) ENVIRONMENT="$OPTARG" ;;
        p) ADMIN_PASSWORD="$OPTARG" ;;
        h) show_usage ;;
        *) show_usage ;;
    esac
done

# Check required parameters
if [ -z "$RESOURCE_GROUP" ] || [ -z "$ADMIN_PASSWORD" ]; then
    print_error "Resource group name and admin password are required."
    show_usage
fi

# Set defaults
LOCATION=${LOCATION:-"eastus"}
ENVIRONMENT=${ENVIRONMENT:-"dev"}

print_header "Starting spoke resources deployment..."

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    print_error "Azure CLI is not installed. Please install it first."
    exit 1
fi

# Check if logged in to Azure
if ! az account show &> /dev/null; then
    print_error "Not logged in to Azure. Please run 'az login' first."
    exit 1
fi

# Check if resource group exists
print_status "Checking if resource group exists..."
if ! az group show --name "$RESOURCE_GROUP" &> /dev/null; then
    print_error "Resource group '$RESOURCE_GROUP' does not exist. Please create it first or deploy the hub-spoke network first."
    exit 1
fi

# Check if hub-spoke network is deployed
print_status "Checking if hub-spoke network is deployed..."
HUB_VNET="vnet-hub-$ENVIRONMENT"
SPOKE1_VNET="vnet-spoke1-$ENVIRONMENT"
SPOKE2_VNET="vnet-spoke2-$ENVIRONMENT"

if ! az network vnet show --resource-group "$RESOURCE_GROUP" --name "$HUB_VNET" &> /dev/null; then
    print_error "Hub VNet '$HUB_VNET' not found. Please deploy the hub-spoke network first."
    exit 1
fi

if ! az network vnet show --resource-group "$RESOURCE_GROUP" --name "$SPOKE1_VNET" &> /dev/null; then
    print_error "Spoke 1 VNet '$SPOKE1_VNET' not found. Please deploy the hub-spoke network first."
    exit 1
fi

if ! az network vnet show --resource-group "$RESOURCE_GROUP" --name "$SPOKE2_VNET" &> /dev/null; then
    print_error "Spoke 2 VNet '$SPOKE2_VNET' not found. Please deploy the hub-spoke network first."
    exit 1
fi

print_status "Hub-spoke network found. Proceeding with spoke resources deployment..."

# Create parameters JSON
PARAMETERS_JSON=$(cat <<EOF
{
  "location": {
    "value": "$LOCATION"
  },
  "environment": {
    "value": "$ENVIRONMENT"
  },
  "project": {
    "value": "hub-spoke"
  },
  "adminUsername": {
    "value": "azureuser"
  },
  "adminPassword": {
    "value": "$ADMIN_PASSWORD"
  },
  "spoke1VNetName": {
    "value": "vnet-spoke1-$ENVIRONMENT"
  },
  "spoke2VNetName": {
    "value": "vnet-spoke2-$ENVIRONMENT"
  },
  "spoke1AppSubnetName": {
    "value": "ApplicationSubnet"
  },
  "spoke1DataSubnetName": {
    "value": "DataSubnet"
  },
  "spoke2AppSubnetName": {
    "value": "ApplicationSubnet"
  },
  "spoke2DataSubnetName": {
    "value": "DataSubnet"
  }
}
EOF
)

# Deploy spoke resources
print_status "Deploying spoke resources..."
DEPLOYMENT_NAME="spoke-resources-deployment-$(date +%Y%m%d-%H%M%S)"

if az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file "spoke-resources.bicep" \
    --parameters "$PARAMETERS_JSON" \
    --name "$DEPLOYMENT_NAME" \
    --verbose; then

    print_status "Spoke resources deployment completed successfully!"

    # Get deployment outputs
    print_header "Deployment Outputs:"

         SPOKE1_STORAGE=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1StorageAccountName.value" -o tsv)
     SPOKE2_STORAGE=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2StorageAccountName.value" -o tsv)
     SPOKE1_VM=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1VmName.value" -o tsv)
     SPOKE2_VM=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2VmName.value" -o tsv)
     SPOKE1_VM_IP=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1VmPublicIp.value" -o tsv)
     SPOKE2_VM_IP=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2VmPublicIp.value" -o tsv)
     SPOKE1_WEB=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1WebAppName.value" -o tsv)
     SPOKE2_WEB=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2WebAppName.value" -o tsv)
     SPOKE1_ACR=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1AcrName.value" -o tsv)
     SPOKE2_ACR=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2AcrName.value" -o tsv)
     SPOKE1_KV=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke1KeyVaultName.value" -o tsv)
     SPOKE2_KV=$(az deployment group show --resource-group "$RESOURCE_GROUP" --name "$DEPLOYMENT_NAME" --query "properties.outputs.spoke2KeyVaultName.value" -o tsv)

         print_output "Spoke 1 Storage Account: $SPOKE1_STORAGE"
     print_output "Spoke 2 Storage Account: $SPOKE2_STORAGE"
     print_output "Spoke 1 VM: $SPOKE1_VM"
     print_output "Spoke 2 VM: $SPOKE2_VM"
     print_output "Spoke 1 VM Public IP: $SPOKE1_VM_IP"
     print_output "Spoke 2 VM Public IP: $SPOKE2_VM_IP"
     print_output "Spoke 1 Web App: $SPOKE1_WEB"
     print_output "Spoke 2 Web App: $SPOKE2_WEB"
     print_output "Spoke 1 Container Registry: $SPOKE1_ACR"
     print_output "Spoke 2 Container Registry: $SPOKE2_ACR"
     print_output "Spoke 1 Key Vault: $SPOKE1_KV"
     print_output "Spoke 2 Key Vault: $SPOKE2_KV"

         print_header "Assessment Resources Deployed:"
     print_output "- 2 Storage Accounts (with intentionally weak security)"
     print_output "- 2 B1s VMs (Ubuntu 22.04 LTS)"
     print_output "- 2 Web Apps (Free tier)"
     print_output "- 2 Container Registries (Basic tier)"
     print_output "- 2 Key Vaults (Standard tier)"

         print_header "Security Issues Intentionally Introduced for Assessment:"
     print_output "- Storage accounts have public blob access enabled"
     print_output "- Storage accounts allow all network access"
     print_output "- Storage accounts use weak TLS version (1.0)"
     print_output "- Key Vaults have RBAC disabled"
     print_output "- Key Vaults have soft delete disabled"
     print_output "- Key Vaults have permissive network ACLs"
     print_output "- Container registries have admin user enabled"
     print_output "- Container registries have public network access enabled"

else
    print_error "Deployment failed."
    exit 1
fi

print_status "Deployment completed successfully!"
