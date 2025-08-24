# Spoke Resources for Hub-Spoke Network Assessment

This directory contains the infrastructure as code (IaC) templates and deployment scripts to populate the spokes of a hub-spoke network architecture with low-cost and free tier resources for security assessment purposes.

## Overview

The spoke resources deployment adds various Azure services to both spokes of the hub-spoke network. These resources are intentionally configured with security issues to facilitate security assessments, penetration testing, and compliance audits.

## Resources Deployed

### Spoke 1 and Spoke 2 (Each spoke gets the same set of resources)

#### Storage Accounts
- **SKU**: Standard_LRS (Free tier - 5GB)
- **Security Issues**:
  - Public blob access enabled
  - Network ACLs set to allow all traffic
  - Minimum TLS version set to 1.0 (weak)

#### Virtual Machines
- **Size**: Standard_B1s (1 vCPU, 1 GB RAM - Low cost)
- **OS**: Ubuntu 22.04 LTS
- **Network**: Connected to Application subnet with public IP
- **Admin**: azureuser / [password from parameters]

#### SQL Servers & Databases
- **Status**: Excluded from deployment due to region compatibility issues in West US 3
- **Note**: Can be added later in supported regions or using different deployment methods

#### Web Apps
- **Tier**: F1 (Free tier)
- **Runtime**: Node.js 18
- **Network**: Public access enabled

#### Container Registries
- **Tier**: Basic (Low cost)
- **Security Issues**:
  - Admin user enabled
  - Public network access enabled

#### Key Vaults
- **Tier**: Standard (Low cost)
- **Security Issues**:
  - RBAC authorization disabled
  - Soft delete disabled
  - Network ACLs set to allow all traffic

## Prerequisites

1. **Hub-Spoke Network**: The hub-spoke network must be deployed first using the `hub-spoke-network.bicep` template.

2. **Azure CLI**: Ensure Azure CLI is installed and you're logged in:
   ```bash
   az login
   az account set --subscription <subscription-id>
   ```

3. **Resource Group**: The resource group must exist and contain the hub-spoke network resources.

## Deployment

### PowerShell Deployment

```powershell
.\deploy-spoke-resources.ps1 -ResourceGroupName "rg-hub-spoke-dev" -Location "eastus" -Environment "dev" -AdminPassword "P@ssw0rd123!"
```

### Bash Deployment

```bash
chmod +x deploy-spoke-resources.sh
./deploy-spoke-resources.sh -g rg-hub-spoke-dev -l eastus -e dev -p 'P@ssw0rd123!'
```

### Manual Deployment with Azure CLI

```bash
az deployment group create \
  --resource-group "rg-hub-spoke-dev" \
  --template-file "spoke-resources.bicep" \
  --parameters "spoke-resources.parameters.json" \
  --name "spoke-resources-deployment"
```

## Cost Estimation

### Monthly Costs (Approximate - US East region)

| Resource | Quantity | Cost per Month |
|----------|----------|----------------|
| Storage Accounts | 2 | $0.00 (Free tier) |
| B1s VMs | 2 | ~$15.00 |
| SQL Basic Databases | 0 | $0.00 (Excluded) |
| Web Apps (F1) | 2 | $0.00 (Free tier) |
| Container Registries (Basic) | 2 | ~$5.00 |
| Key Vaults (Standard) | 2 | ~$3.00 |
| **Total** | | **~$23.00/month** |

*Note: Costs may vary by region and actual usage.*

## Security Issues for Assessment

The following security issues are intentionally introduced for assessment purposes:

### Storage Accounts
- ✅ Public blob access enabled
- ✅ Network ACLs allow all traffic
- ✅ Weak TLS version (1.0)

### SQL Servers
- ⚠️ Excluded from deployment (region compatibility)
- Note: Can be added in supported regions

### Key Vaults
- ✅ RBAC authorization disabled
- ✅ Soft delete disabled
- ✅ Network ACLs allow all traffic

### Container Registries
- ✅ Admin user enabled
- ✅ Public network access enabled

### Network Security
- ✅ VMs have public IPs
- ✅ Web apps have public access
- ✅ No private endpoints configured

## Assessment Scenarios

This environment is designed to test various security assessment scenarios:

### 1. Storage Security Assessment
- Test for publicly accessible blobs
- Assess network security controls
- Validate encryption and TLS settings

### 2. Database Security Assessment
- Note: SQL servers excluded from current deployment
- Can be added for SQL injection testing in supported regions
- Alternative: Use web apps for injection testing scenarios

### 3. Key Vault Security Assessment
- Test access control mechanisms
- Assess secret management practices
- Validate network security

### 4. Container Security Assessment
- Test registry access controls
- Assess image security
- Validate network exposure

### 5. Network Security Assessment
- Test lateral movement possibilities
- Assess subnet isolation
- Validate routing and peering

## Cleanup

To remove all spoke resources:

```bash
# Delete the deployment
az deployment group delete --resource-group "rg-hub-spoke-dev" --name "spoke-resources-deployment"

# Or delete individual resources
az storage account delete --name <storage-account-name> --resource-group "rg-hub-spoke-dev" --yes
az vm delete --name <vm-name> --resource-group "rg-hub-spoke-dev" --yes
# az sql server delete --name <sql-server-name> --resource-group "rg-hub-spoke-dev" --yes
az webapp delete --name <webapp-name> --resource-group "rg-hub-spoke-dev"
az acr delete --name <acr-name> --resource-group "rg-hub-spoke-dev" --yes
az keyvault delete --name <keyvault-name> --resource-group "rg-hub-spoke-dev"
```

## Files Description

- `spoke-resources.bicep`: Main Bicep template defining all spoke resources
- `spoke-resources.parameters.json`: Parameter file with sample values
- `deploy-spoke-resources.ps1`: PowerShell deployment script
- `deploy-spoke-resources.sh`: Bash deployment script
- `spoke-resources-README.md`: This documentation file

## Security Notice

⚠️ **IMPORTANT**: This environment is intentionally configured with security vulnerabilities for assessment purposes. Do not deploy this in production or any environment containing sensitive data. Always clean up resources after assessment activities.

## Support

For issues or questions regarding the spoke resources deployment:

1. Check the deployment logs for specific error messages
2. Verify that the hub-spoke network is properly deployed
3. Ensure you have the necessary permissions in your Azure subscription
4. Review the Azure documentation for specific service requirements

## Contributing

When contributing to this template:

1. Maintain the security assessment focus
2. Keep resources in the free/low-cost tier
3. Document any new security issues introduced
4. Update cost estimates for new resources
5. Test deployments in a clean environment
