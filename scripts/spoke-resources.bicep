@description('The location for all resources')
param location string = resourceGroup().location

@description('Environment tag for resources')
param environment string = 'dev'

@description('Project tag for resources')
param project string = 'hub-spoke'

@description('Admin username for VMs')
param adminUsername string = 'azureuser'

@description('Admin password for VMs')
@secure()
param adminPassword string

@description('Spoke 1 VNet name')
param spoke1VNetName string = 'vnet-spoke1-${environment}'

@description('Spoke 2 VNet name')
param spoke2VNetName string = 'vnet-spoke2-${environment}'

@description('Spoke 1 Application subnet name')
param spoke1AppSubnetName string = 'ApplicationSubnet'

@description('Spoke 1 Data subnet name')
param spoke1DataSubnetName string = 'DataSubnet'

@description('Spoke 2 Application subnet name')
param spoke2AppSubnetName string = 'ApplicationSubnet'

@description('Spoke 2 Data subnet name')
param spoke2DataSubnetName string = 'DataSubnet'

// Common tags
var commonTags = {
  Environment: environment
  Project: project
  ManagedBy: 'Bicep'
  Owner: 'DevOps'
  Purpose: 'Assessment'
}

// Get existing VNets
resource spoke1VNet 'Microsoft.Network/virtualNetworks@2023-09-01' existing = {
  name: spoke1VNetName
}

resource spoke2VNet 'Microsoft.Network/virtualNetworks@2023-09-01' existing = {
  name: spoke2VNetName
}

// Get existing subnets
resource spoke1AppSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: spoke1VNet
  name: spoke1AppSubnetName
}

resource spoke1DataSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: spoke1VNet
  name: spoke1DataSubnetName
}

resource spoke2AppSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: spoke2VNet
  name: spoke2AppSubnetName
}

resource spoke2DataSubnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: spoke2VNet
  name: spoke2DataSubnetName
}

// Storage Accounts (Free Tier - 5GB each)
resource spoke1StorageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'stspoke1${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_0' // Intentionally weak for assessment
    allowBlobPublicAccess: true // Intentionally enabled for assessment
    networkAcls: {
      defaultAction: 'Allow' // Intentionally permissive for assessment
    }
  }
}

resource spoke2StorageAccount 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'stspoke2${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_0' // Intentionally weak for assessment
    allowBlobPublicAccess: true // Intentionally enabled for assessment
    networkAcls: {
      defaultAction: 'Allow' // Intentionally permissive for assessment
    }
  }
}

// Public IPs for VMs
resource spoke1VmPublicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = {
  name: 'pip-spoke1-vm-${environment}'
  location: location
  tags: commonTags
  sku: {
    name: 'Basic'
  }
  properties: {
    publicIPAllocationMethod: 'Dynamic'
  }
}

resource spoke2VmPublicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = {
  name: 'pip-spoke2-vm-${environment}'
  location: location
  tags: commonTags
  sku: {
    name: 'Basic'
  }
  properties: {
    publicIPAllocationMethod: 'Dynamic'
  }
}

// Network Interfaces for VMs
resource spoke1VmNic 'Microsoft.Network/networkInterfaces@2023-09-01' = {
  name: 'nic-spoke1-vm-${environment}'
  location: location
  tags: commonTags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: spoke1VmPublicIp.id
          }
          subnet: {
            id: spoke1AppSubnet.id
          }
        }
      }
    ]
  }
}

resource spoke2VmNic 'Microsoft.Network/networkInterfaces@2023-09-01' = {
  name: 'nic-spoke2-vm-${environment}'
  location: location
  tags: commonTags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: spoke2VmPublicIp.id
          }
          subnet: {
            id: spoke2AppSubnet.id
          }
        }
      }
    ]
  }
}

// B1s VMs (Low cost - 1 vCPU, 1 GB RAM)
resource spoke1Vm 'Microsoft.Compute/virtualMachines@2023-07-01' = {
  name: 'vm-spoke1-${environment}'
  location: location
  tags: commonTags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: 'spoke1vm'
      adminUsername: adminUsername
      adminPassword: adminPassword
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: spoke1VmNic.id
        }
      ]
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts'
        version: 'latest'
      }
      osDisk: {
        name: 'osdisk-spoke1-vm'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
  }
}

resource spoke2Vm 'Microsoft.Compute/virtualMachines@2023-07-01' = {
  name: 'vm-spoke2-${environment}'
  location: location
  tags: commonTags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: 'spoke2vm'
      adminUsername: adminUsername
      adminPassword: adminPassword
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: spoke2VmNic.id
        }
      ]
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts'
        version: 'latest'
      }
      osDisk: {
        name: 'osdisk-spoke2-vm'
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
  }
}

// SQL Server (Free tier - Basic) - Commented out due to region issues
// resource spoke1SqlServer 'Microsoft.Sql/servers@2023-05-01-preview' = {
//   name: 'sql-spoke1-${uniqueString(resourceGroup().id)}'
//   location: location
//   tags: commonTags
//   properties: {
//     administratorLogin: adminUsername
//     administratorLoginPassword: adminPassword
//     version: '12.0'
//     minimalTlsVersion: '1.0' // Intentionally weak for assessment
//   }
// }

// resource spoke2SqlServer 'Microsoft.Sql/servers@2023-05-01-preview' = {
//   name: 'sql-spoke2-${uniqueString(resourceGroup().id)}'
//   location: location
//   tags: commonTags
//   properties: {
//     administratorLogin: adminUsername
//     administratorLoginPassword: adminPassword
//     version: '12.0'
//     minimalTlsVersion: '1.0' // Intentionally weak for assessment
//   }
// }

// SQL Databases (Free tier - Basic) - Commented out due to region issues
// resource spoke1Database 'Microsoft.Sql/servers/databases@2023-05-01-preview' = {
//   parent: spoke1SqlServer
//   name: 'db-spoke1-${environment}'
//   location: location
//   tags: commonTags
//   sku: {
//     name: 'Basic'
//     tier: 'Basic'
//   }
//   properties: {
//     collation: 'SQL_Latin1_General_CP1_CI_AS'
//     maxSizeBytes: 2147483648 // 2GB for Basic tier
//   }
// }

// resource spoke2Database 'Microsoft.Sql/servers/databases@2023-05-01-preview' = {
//   parent: spoke2SqlServer
//   name: 'db-spoke2-${environment}'
//   location: location
//   tags: commonTags
//   sku: {
//     name: 'Basic'
//     tier: 'Basic'
//   }
//   properties: {
//     collation: 'SQL_Latin1_General_CP1_CI_AS'
//     maxSizeBytes: 2147483648 // 2GB for Basic tier
//   }
// }

// SQL Server Firewall Rules (Intentionally permissive for assessment) - Commented out due to region issues
// resource spoke1SqlFirewallRule 'Microsoft.Sql/servers/firewallRules@2023-05-01-preview' = {
//   parent: spoke1SqlServer
//   name: 'AllowAllWindowsAzureIps'
//   properties: {
//     startIpAddress: '0.0.0.0'
//     endIpAddress: '0.0.0.0'
//   }
// }

// resource spoke2SqlFirewallRule 'Microsoft.Sql/servers/firewallRules@2023-05-01-preview' = {
//   parent: spoke2SqlServer
//   name: 'AllowAllWindowsAzureIps'
//   properties: {
//     startIpAddress: '0.0.0.0'
//     endIpAddress: '0.0.0.0'
//   }
// }

// App Service Plans (Free tier)
resource spoke1AppServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: 'asp-spoke1-${environment}'
  location: location
  tags: commonTags
  sku: {
    name: 'F1'
    tier: 'Free'
  }
  properties: {
    reserved: false
  }
}

resource spoke2AppServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: 'asp-spoke2-${environment}'
  location: location
  tags: commonTags
  sku: {
    name: 'F1'
    tier: 'Free'
  }
  properties: {
    reserved: false
  }
}

// Web Apps (Free tier)
resource spoke1WebApp 'Microsoft.Web/sites@2023-01-01' = {
  name: 'web-spoke1-${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  properties: {
    serverFarmId: spoke1AppServicePlan.id
    siteConfig: {
      appSettings: [
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '~18'
        }
      ]
    }
  }
}

resource spoke2WebApp 'Microsoft.Web/sites@2023-01-01' = {
  name: 'web-spoke2-${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  properties: {
    serverFarmId: spoke2AppServicePlan.id
    siteConfig: {
      appSettings: [
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '~18'
        }
      ]
    }
  }
}

// Container Registry (Basic tier - low cost)
resource spoke1Acr 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
  name: 'acrspoke1${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  sku: {
    name: 'Basic'
  }
  properties: {
    adminUserEnabled: true // Intentionally enabled for assessment
    publicNetworkAccess: 'Enabled' // Intentionally enabled for assessment
  }
}

resource spoke2Acr 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
  name: 'acrspoke2${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  sku: {
    name: 'Basic'
  }
  properties: {
    adminUserEnabled: true // Intentionally enabled for assessment
    publicNetworkAccess: 'Enabled' // Intentionally enabled for assessment
  }
}

// Key Vaults (Standard tier - low cost)
resource spoke1KeyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-spoke1-${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: subscription().tenantId
    enableRbacAuthorization: false // Intentionally disabled for assessment
    enableSoftDelete: false // Intentionally disabled for assessment
    networkAcls: {
      defaultAction: 'Allow' // Intentionally permissive for assessment
    }
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: '00000000-0000-0000-0000-000000000000' // Placeholder - will be updated after deployment
        permissions: {
          keys: ['all']
          secrets: ['all']
          certificates: ['all']
        }
      }
    ]
  }
}

resource spoke2KeyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-spoke2-${uniqueString(resourceGroup().id)}'
  location: location
  tags: commonTags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: subscription().tenantId
    enableRbacAuthorization: false // Intentionally disabled for assessment
    enableSoftDelete: false // Intentionally disabled for assessment
    networkAcls: {
      defaultAction: 'Allow' // Intentionally permissive for assessment
    }
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: '00000000-0000-0000-0000-000000000000' // Placeholder - will be updated after deployment
        permissions: {
          keys: ['all']
          secrets: ['all']
          certificates: ['all']
        }
      }
    ]
  }
}

// Outputs
output spoke1StorageAccountName string = spoke1StorageAccount.name
output spoke2StorageAccountName string = spoke2StorageAccount.name
output spoke1VmName string = spoke1Vm.name
output spoke2VmName string = spoke2Vm.name
output spoke1VmPublicIp string = spoke1VmPublicIp.properties.ipAddress
output spoke2VmPublicIp string = spoke2VmPublicIp.properties.ipAddress
output spoke1WebAppName string = spoke1WebApp.name
output spoke2WebAppName string = spoke2WebApp.name
output spoke1AcrName string = spoke1Acr.name
output spoke2AcrName string = spoke2Acr.name
output spoke1KeyVaultName string = spoke1KeyVault.name
output spoke2KeyVaultName string = spoke2KeyVault.name
