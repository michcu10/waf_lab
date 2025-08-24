# Hub and Spoke Network Architecture - Bicep Template

This Bicep template creates a comprehensive hub and spoke network architecture in Azure following Microsoft best practices. The architecture includes proper subnetting, Network Security Groups (NSGs), route tables, and VNet peerings.

## Architecture Overview

The hub and spoke model consists of:

### Hub VNet (10.0.0.0/16)
- **GatewaySubnet** (10.0.0.0/27) - For VPN Gateway or ExpressRoute Gateway
- **AzureFirewallSubnet** (10.0.1.0/26) - For Azure Firewall
- **ManagementSubnet** (10.0.2.0/24) - For management and monitoring tools
- **DMZSubnet** (10.0.3.0/24) - For public-facing services

### Spoke 1 VNet (10.1.0.0/16)
- **ApplicationSubnet** (10.1.0.0/24) - For application workloads
- **DataSubnet** (10.1.1.0/24) - For data tier workloads

### Spoke 2 VNet (10.2.0.0/16)
- **ApplicationSubnet** (10.2.0.0/24) - For application workloads
- **DataSubnet** (10.2.1.0/24) - For data tier workloads

## Features

### Network Security Groups (NSGs)
Each subnet has a dedicated NSG with appropriate security rules:

#### Hub NSGs
- **Management NSG**: Allows RDP/SSH from hub VNet for management
- **DMZ NSG**: Allows HTTP/HTTPS traffic from internet

**Note**: GatewaySubnet and AzureFirewallSubnet do not have NSGs attached as Azure does not allow NSGs on these specialized subnets.

#### Spoke NSGs
- **Application NSGs**: Allow HTTP/HTTPS from hub and internal communication
- **Data NSGs**: Allow traffic from application subnets and hub VNet

### Route Tables
- Spoke VNets use route tables to route traffic through the hub
- Default route (0.0.0.0/0) points to Virtual Appliance (Azure Firewall IP: 10.0.1.4)

### VNet Peerings
- Bidirectional peering between hub and each spoke
- Gateway transit enabled for hub-to-spoke communication
- Remote gateway usage disabled (requires actual gateway deployment)

## Prerequisites

- Azure CLI installed and configured
- Bicep CLI installed
- Appropriate Azure subscription and permissions
- Resource group created

## Deployment

### Option 1: Using Azure CLI

```bash
# Deploy using parameters file
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file hub-spoke-network.bicep \
  --parameters @hub-spoke-network.parameters.json

# Deploy with custom parameters
az deployment group create \
  --resource-group <your-resource-group> \
  --template-file hub-spoke-network.bicep \
  --parameters environment=prod project=myproject
```

### Option 2: Using PowerShell

```powershell
# Deploy using parameters file
New-AzResourceGroupDeployment `
  -ResourceGroupName "<your-resource-group>" `
  -TemplateFile "hub-spoke-network.bicep" `
  -TemplateParameterFile "hub-spoke-network.parameters.json"

# Deploy with custom parameters
New-AzResourceGroupDeployment `
  -ResourceGroupName "<your-resource-group>" `
  -TemplateFile "hub-spoke-network.bicep" `
  -ParameterObject @{environment="prod"; project="myproject"}
```

## Parameters

| Parameter | Description | Default Value |
|-----------|-------------|---------------|
| `environment` | Environment tag (dev, test, prod) | `dev` |
| `project` | Project tag for resource organization | `hub-spoke` |
| `hubVNetName` | Name of the hub VNet | `vnet-hub-{environment}` |
| `hubVNetAddressSpace` | Hub VNet address space | `['10.0.0.0/16']` |
| `hubGatewaySubnetAddressSpace` | Gateway subnet address space | `10.0.0.0/27` |
| `hubFirewallSubnetAddressSpace` | Firewall subnet address space | `10.0.1.0/26` |
| `hubManagementSubnetAddressSpace` | Management subnet address space | `10.0.2.0/24` |
| `hubDmzSubnetAddressSpace` | DMZ subnet address space | `10.0.3.0/24` |
| `spoke1VNetName` | Name of spoke 1 VNet | `vnet-spoke1-{environment}` |
| `spoke1VNetAddressSpace` | Spoke 1 VNet address space | `['10.1.0.0/16']` |
| `spoke1AppSubnetAddressSpace` | Spoke 1 app subnet address space | `10.1.0.0/24` |
| `spoke1DataSubnetAddressSpace` | Spoke 1 data subnet address space | `10.1.1.0/24` |
| `spoke2VNetName` | Name of spoke 2 VNet | `vnet-spoke2-{environment}` |
| `spoke2VNetAddressSpace` | Spoke 2 VNet address space | `['10.2.0.0/16']` |
| `spoke2AppSubnetAddressSpace` | Spoke 2 app subnet address space | `10.2.0.0/24` |
| `spoke2DataSubnetAddressSpace` | Spoke 2 data subnet address space | `10.2.1.0/24` |

## Outputs

The template provides the following outputs:

- `hubVNetName`: Name of the hub VNet
- `hubVNetId`: Resource ID of the hub VNet
- `spoke1VNetName`: Name of spoke 1 VNet
- `spoke1VNetId`: Resource ID of spoke 1 VNet
- `spoke2VNetName`: Name of spoke 2 VNet
- `spoke2VNetId`: Resource ID of spoke 2 VNet
- `hubVNetAddressSpace`: Hub VNet address space
- `spoke1VNetAddressSpace`: Spoke 1 VNet address space
- `spoke2VNetAddressSpace`: Spoke 2 VNet address space

## Best Practices Implemented

1. **Proper Subnetting**: Each subnet is appropriately sized for its purpose
2. **Network Security Groups**: Every subnet has a dedicated NSG with least-privilege access
3. **Route Tables**: Spoke VNets route traffic through the hub for centralized control
4. **VNet Peerings**: Properly configured bidirectional peerings with gateway transit
5. **Naming Convention**: Consistent naming with environment tags
6. **Resource Tagging**: All resources are tagged for cost management and organization
7. **Security Rules**: NSG rules follow the principle of least privilege
8. **Address Space Planning**: Non-overlapping address spaces for all VNets

## Next Steps

After deploying this template, you may want to:

1. **Add VPN Gateway** to the GatewaySubnet for on-premises connectivity
2. **Deploy Azure Firewall** to the AzureFirewallSubnet for centralized security
3. **Add Virtual Machines** to the appropriate subnets
4. **Configure Azure Bastion** for secure management access
5. **Set up monitoring and logging** for network security groups
6. **Configure Azure Private Link** for secure service connectivity

## Security Considerations

- All NSGs include a "DenyAllInbound" rule as the lowest priority
- Traffic between spokes must go through the hub
- Management access is restricted to the hub VNet
- DMZ subnet allows public access only for HTTP/HTTPS
- Data subnets only allow traffic from application subnets and hub

## Cost Optimization

- Use appropriate VM sizes for your workloads
- Consider using Azure Reserved Instances for long-running workloads
- Monitor network egress costs between regions
- Use Azure Cost Management to track and optimize spending

## Troubleshooting

### Common Issues

1. **Deployment Fails**: Ensure you have the necessary permissions in your Azure subscription
2. **NSG Rules Not Working**: Check the priority order of NSG rules
3. **Peering Issues**: Verify that address spaces don't overlap
4. **Route Table Issues**: Ensure the Virtual Network Gateway is deployed before using route tables

### Validation

Before deployment, validate the template:

```bash
az bicep build --file hub-spoke-network.bicep
```

## Support

For issues or questions about this template, please refer to:
- [Azure Virtual Network documentation](https://docs.microsoft.com/en-us/azure/virtual-network/)
- [Azure Bicep documentation](https://docs.microsoft.com/en-us/azure/azure-resource-manager/bicep/)
- [Hub and Spoke architecture guidance](https://docs.microsoft.com/en-us/azure/architecture/reference-architectures/hybrid-networking/hub-spoke)
