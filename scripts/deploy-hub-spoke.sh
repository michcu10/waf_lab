#!/bin/bash

# Hub and Spoke Network Deployment Script
# This script deploys the hub and spoke network architecture using Bicep

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -g, --resource-group    Resource group name (required)"
    echo "  -l, --location          Azure region (default: current location)"
    echo "  -e, --environment       Environment (dev, test, prod) (default: dev)"
    echo "  -p, --project           Project name (default: hub-spoke)"
    echo "  -f, --parameters-file   Parameters file path (default: hub-spoke-network.parameters.json)"
    echo "  -d, --dry-run           Validate template without deploying"
    echo "  -h, --help              Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -g my-rg -l eastus"
    echo "  $0 -g my-rg -e prod -p myproject"
    echo "  $0 -g my-rg -f custom-parameters.json"
    echo "  $0 -g my-rg -d"
}

# Default values
RESOURCE_GROUP=""
LOCATION=""
ENVIRONMENT="dev"
PROJECT="hub-spoke"
PARAMETERS_FILE="hub-spoke-network.parameters.json"
DRY_RUN=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -g|--resource-group)
            RESOURCE_GROUP="$2"
            shift 2
            ;;
        -l|--location)
            LOCATION="$2"
            shift 2
            ;;
        -e|--environment)
            ENVIRONMENT="$2"
            shift 2
            ;;
        -p|--project)
            PROJECT="$2"
            shift 2
            ;;
        -f|--parameters-file)
            PARAMETERS_FILE="$2"
            shift 2
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Validate required parameters
if [[ -z "$RESOURCE_GROUP" ]]; then
    print_error "Resource group name is required"
    show_usage
    exit 1
fi

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    print_error "Azure CLI is not installed. Please install it first."
    exit 1
fi

# Check if user is logged in
if ! az account show &> /dev/null; then
    print_error "You are not logged in to Azure. Please run 'az login' first."
    exit 1
fi

# Check if Bicep is installed
if ! command -v az bicep &> /dev/null; then
    print_error "Bicep CLI is not installed. Please install it first."
    exit 1
fi

# Get current location if not specified
if [[ -z "$LOCATION" ]]; then
    LOCATION=$(az group show --name "$RESOURCE_GROUP" --query location -o tsv 2>/dev/null || echo "")
    if [[ -z "$LOCATION" ]]; then
        print_error "Location not specified and could not determine from resource group. Please specify location."
        exit 1
    fi
fi

# Check if resource group exists
if ! az group show --name "$RESOURCE_GROUP" &> /dev/null; then
    print_warning "Resource group '$RESOURCE_GROUP' does not exist. Creating it..."
    az group create --name "$RESOURCE_GROUP" --location "$LOCATION"
    print_success "Resource group '$RESOURCE_GROUP' created successfully"
fi

# Check if template file exists
if [[ ! -f "hub-spoke-network.bicep" ]]; then
    print_error "Template file 'hub-spoke-network.bicep' not found in current directory"
    exit 1
fi

# Check if parameters file exists
if [[ ! -f "$PARAMETERS_FILE" ]]; then
    print_warning "Parameters file '$PARAMETERS_FILE' not found. Using default parameters."
    PARAMETERS_FILE=""
fi

# Build and validate the Bicep template
print_status "Building and validating Bicep template..."
if ! az bicep build --file hub-spoke-network.bicep; then
    print_error "Bicep template validation failed"
    exit 1
fi
print_success "Bicep template validation passed"

# Prepare deployment command
DEPLOYMENT_NAME="hub-spoke-deployment-$(date +%Y%m%d-%H%M%S)"

if [[ "$DRY_RUN" == true ]]; then
    print_status "Performing dry run (validation only)..."
    if [[ -n "$PARAMETERS_FILE" ]]; then
        az deployment group validate \
            --resource-group "$RESOURCE_GROUP" \
            --template-file hub-spoke-network.bicep \
            --parameters @$PARAMETERS_FILE \
            --parameters environment="$ENVIRONMENT" project="$PROJECT"
    else
        az deployment group validate \
            --resource-group "$RESOURCE_GROUP" \
            --template-file hub-spoke-network.bicep \
            --parameters environment="$ENVIRONMENT" project="$PROJECT"
    fi
    print_success "Dry run completed successfully"
else
    print_status "Starting deployment..."
    print_status "Resource Group: $RESOURCE_GROUP"
    print_status "Location: $LOCATION"
    print_status "Environment: $ENVIRONMENT"
    print_status "Project: $PROJECT"
    print_status "Deployment Name: $DEPLOYMENT_NAME"

    if [[ -n "$PARAMETERS_FILE" ]]; then
        print_status "Using parameters file: $PARAMETERS_FILE"
        az deployment group create \
            --resource-group "$RESOURCE_GROUP" \
            --template-file hub-spoke-network.bicep \
            --parameters @$PARAMETERS_FILE \
            --parameters environment="$ENVIRONMENT" project="$PROJECT" \
            --name "$DEPLOYMENT_NAME" \
            --verbose
    else
        print_status "Using default parameters"
        az deployment group create \
            --resource-group "$RESOURCE_GROUP" \
            --template-file hub-spoke-network.bicep \
            --parameters environment="$ENVIRONMENT" project="$PROJECT" \
            --name "$DEPLOYMENT_NAME" \
            --verbose
    fi

    if [[ $? -eq 0 ]]; then
        print_success "Deployment completed successfully!"

        # Show outputs
        print_status "Deployment outputs:"
        az deployment group show \
            --resource-group "$RESOURCE_GROUP" \
            --name "$DEPLOYMENT_NAME" \
            --query properties.outputs \
            --output table
    else
        print_error "Deployment failed"
        exit 1
    fi
fi

print_success "Script completed successfully!"
