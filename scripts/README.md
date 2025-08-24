# Azure Hub-Spoke Network Assessment Environment

This directory contains Infrastructure as Code (IaC) templates and deployment scripts for creating a hub-spoke network architecture with assessment resources for security testing and compliance audits.

## 📁 Contents

### Hub-Spoke Network Infrastructure
- `hub-spoke-network.bicep` - Main Bicep template for hub-spoke network architecture
- `hub-spoke-network.parameters.json` - Parameter file for hub-spoke network
- `deploy-hub-spoke.ps1` - PowerShell deployment script for hub-spoke network
- `deploy-hub-spoke.sh` - Bash deployment script for hub-spoke network
- `hub-spoke-network-README.md` - Detailed documentation for hub-spoke network

### Spoke Resources (Assessment Environment)
- `spoke-resources.bicep` - Bicep template for assessment resources in spokes
- `spoke-resources.parameters.json` - Parameter file for spoke resources
- `deploy-spoke-resources.ps1` - PowerShell deployment script for spoke resources
- `deploy-spoke-resources.sh` - Bash deployment script for spoke resources
- `spoke-resources-README.md` - Detailed documentation for spoke resources

### Documentation
- `deployment-summary.md` - Summary of deployed resources and assessment scenarios
- `architecture-diagram.md` - Visual representation of the hub-spoke architecture

## 🏗️ Architecture Overview

### Hub VNet
- **Address Space**: 10.0.0.0/16
- **Subnets**:
  - GatewaySubnet (10.0.0.0/27)
  - AzureFirewallSubnet (10.0.1.0/26)
  - ManagementSubnet (10.0.2.0/24)
  - DMZSubnet (10.0.3.0/24)

### Spoke VNets
- **Spoke 1**: 10.1.0.0/16
  - ApplicationSubnet (10.1.0.0/24)
  - DataSubnet (10.1.1.0/24)
- **Spoke 2**: 10.2.0.0/16
  - ApplicationSubnet (10.2.0.0/24)
  - DataSubnet (10.2.1.0/24)

## 🚀 Quick Start

### Prerequisites

1. **Azure CLI**: Ensure Azure CLI is installed and you're logged in
   ```bash
   az login
   az account set --subscription <subscription-id>
   ```

2. **Bicep CLI**: Ensure Bicep is installed
   ```bash
   az bicep install
   ```

### Step 1: Deploy Hub-Spoke Network

#### Using PowerShell
```powershell
.\deploy-hub-spoke.ps1 -ResourceGroupName "rg-hub-spoke-dev" -Location "westus3" -Environment "dev"
```

#### Using Bash
```bash
chmod +x deploy-hub-spoke.sh
./deploy-hub-spoke.sh -g rg-hub-spoke-dev -l westus3 -e dev
```

### Step 2: Deploy Spoke Resources

#### Using PowerShell
```powershell
.\deploy-spoke-resources.ps1 -ResourceGroupName "rg-hub-spoke-dev" -Location "westus3" -Environment "dev" -AdminPassword "P@ssw0rd123!"
```

#### Using Bash
```bash
chmod +x deploy-spoke-resources.sh
./deploy-spoke-resources.sh -g rg-hub-spoke-dev -l westus3 -e dev -p 'P@ssw0rd123!'
```

## 📋 Deployed Resources

### Hub-Spoke Network
- **3 Virtual Networks** (Hub + 2 Spokes)
- **Network Security Groups** for each subnet
- **Route Tables** for traffic control
- **VNet Peerings** between hub and spokes

### Spoke Resources (Per Spoke)
- **Storage Account** (Free tier) - with intentionally weak security
- **B1s VM** (Low cost) - Ubuntu 22.04 LTS with public IP
- **Web App** (Free tier) - Node.js 18 runtime
- **Container Registry** (Basic tier) - with admin access enabled
- **Key Vault** (Standard tier) - with weak security configurations

## 🔒 Security Issues for Assessment

The environment is intentionally configured with security vulnerabilities for assessment:

### Storage Accounts
- ✅ Public blob access enabled
- ✅ Network ACLs allow all traffic
- ✅ Weak TLS version (1.0)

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

## 💰 Cost Estimation

| Resource | Quantity | Monthly Cost (West US 3) |
|----------|----------|---------------------------|
| Storage Accounts | 2 | $0.00 (Free tier) |
| B1s VMs | 2 | ~$15.00 |
| Web Apps (F1) | 2 | $0.00 (Free tier) |
| Container Registries (Basic) | 2 | ~$5.00 |
| Key Vaults (Standard) | 2 | ~$3.00 |
| **Total** | | **~$23.00/month** |

## 🎯 Assessment Scenarios

This environment is designed for:

1. **Storage Security Assessment**
   - Test public blob access
   - Assess network security controls
   - Validate encryption and TLS settings

2. **VM Security Assessment**
   - Test SSH access and authentication
   - Assess network connectivity
   - Test lateral movement possibilities

3. **Key Vault Security Assessment**
   - Test access control mechanisms
   - Assess secret management practices
   - Validate network security

4. **Container Security Assessment**
   - Test registry access controls
   - Assess image security
   - Validate network exposure

5. **Web Application Security Assessment**
   - Test web app access
   - Assess application security
   - Validate runtime configurations

## 🧹 Cleanup

When you're done with assessment:

```bash
# Delete the entire resource group
az group delete --name rg-hub-spoke-dev --yes --no-wait

# Or delete individual deployments
az deployment group delete --resource-group rg-hub-spoke-dev --name <deployment-name>
```

## 📚 Documentation

- **`hub-spoke-network-README.md`** - Detailed hub-spoke network documentation
- **`spoke-resources-README.md`** - Detailed spoke resources documentation
- **`deployment-summary.md`** - Summary of deployed resources and assessment scenarios
- **`architecture-diagram.md`** - Visual architecture representation

## ⚠️ Security Notice

**IMPORTANT**: This environment is intentionally configured with security vulnerabilities for assessment purposes. Do not deploy this in production or any environment containing sensitive data. Always clean up resources after assessment activities.

## 🆘 Support

For issues or questions:
1. Check the detailed README files for each component
2. Review deployment logs in Azure portal
3. Use Azure CLI for troubleshooting
4. Check Azure documentation for specific service requirements
