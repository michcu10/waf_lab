

@description('The location for all resources')
param location string = resourceGroup().location

@description('Environment tag for resources')
param environment string = 'dev'

@description('Project tag for resources')
param project string = 'hub-spoke'

// Hub VNet Parameters
@description('Hub VNet name')
param hubVNetName string = 'vnet-hub-${environment}'

@description('Hub VNet address space')
param hubVNetAddressSpace array = ['10.0.0.0/16']

@description('Hub Gateway subnet address space')
param hubGatewaySubnetAddressSpace string = '10.0.0.0/27'

@description('Hub Azure Firewall subnet address space')
param hubFirewallSubnetAddressSpace string = '10.0.1.0/26'

@description('Hub Management subnet address space')
param hubManagementSubnetAddressSpace string = '10.0.2.0/24'

@description('Hub DMZ subnet address space')
param hubDmzSubnetAddressSpace string = '10.0.3.0/24'

// Spoke VNet Parameters
@description('Spoke 1 VNet name')
param spoke1VNetName string = 'vnet-spoke1-${environment}'

@description('Spoke 1 VNet address space')
param spoke1VNetAddressSpace array = ['10.1.0.0/16']

@description('Spoke 1 Application subnet address space')
param spoke1AppSubnetAddressSpace string = '10.1.0.0/24'

@description('Spoke 1 Data subnet address space')
param spoke1DataSubnetAddressSpace string = '10.1.1.0/24'

@description('Spoke 2 VNet name')
param spoke2VNetName string = 'vnet-spoke2-${environment}'

@description('Spoke 2 VNet address space')
param spoke2VNetAddressSpace array = ['10.2.0.0/16']

@description('Spoke 2 Application subnet address space')
param spoke2AppSubnetAddressSpace string = '10.2.0.0/24'

@description('Spoke 2 Data subnet address space')
param spoke2DataSubnetAddressSpace string = '10.2.1.0/24'

// Common tags
var commonTags = {
  Environment: environment
  Project: project
  ManagedBy: 'Bicep'
  Owner: 'DevOps'
}

// Hub VNet
resource hubVNet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: hubVNetName
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: hubVNetAddressSpace
    }
    subnets: [
      {
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: hubGatewaySubnetAddressSpace
        }
      }
      {
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefix: hubFirewallSubnetAddressSpace
        }
      }
      {
        name: 'ManagementSubnet'
        properties: {
          addressPrefix: hubManagementSubnetAddressSpace
          networkSecurityGroup: {
            id: hubManagementNsg.id
          }
        }
      }
      {
        name: 'DMZSubnet'
        properties: {
          addressPrefix: hubDmzSubnetAddressSpace
          networkSecurityGroup: {
            id: hubDmzNsg.id
          }
        }
      }
    ]
  }
}

// Spoke 1 VNet
resource spoke1VNet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: spoke1VNetName
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: spoke1VNetAddressSpace
    }
    subnets: [
      {
        name: 'ApplicationSubnet'
        properties: {
          addressPrefix: spoke1AppSubnetAddressSpace
          networkSecurityGroup: {
            id: spoke1AppNsg.id
          }
          routeTable: {
            id: spoke1RouteTable.id
          }
        }
      }
      {
        name: 'DataSubnet'
        properties: {
          addressPrefix: spoke1DataSubnetAddressSpace
          networkSecurityGroup: {
            id: spoke1DataNsg.id
          }
          routeTable: {
            id: spoke1RouteTable.id
          }
        }
      }
    ]
  }
}

// Spoke 2 VNet
resource spoke2VNet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: spoke2VNetName
  location: location
  tags: commonTags
  properties: {
    addressSpace: {
      addressPrefixes: spoke2VNetAddressSpace
    }
    subnets: [
      {
        name: 'ApplicationSubnet'
        properties: {
          addressPrefix: spoke2AppSubnetAddressSpace
          networkSecurityGroup: {
            id: spoke2AppNsg.id
          }
          routeTable: {
            id: spoke2RouteTable.id
          }
        }
      }
      {
        name: 'DataSubnet'
        properties: {
          addressPrefix: spoke2DataSubnetAddressSpace
          networkSecurityGroup: {
            id: spoke2DataNsg.id
          }
          routeTable: {
            id: spoke2RouteTable.id
          }
        }
      }
    ]
  }
}

// Hub Network Security Groups



resource hubManagementNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-hub-management-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowRDPFromHub'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '3389'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowSSHFromHub'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

resource hubDmzNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-hub-dmz-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowHTTP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowHTTPS'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// Spoke 1 Network Security Groups
resource spoke1AppNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-spoke1-app-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowHTTP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowHTTPS'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowInternalCommunication'
        properties: {
          priority: 120
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: spoke1VNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

resource spoke1DataNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-spoke1-data-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowFromAppSubnet'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: spoke1AppSubnetAddressSpace
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowFromHub'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// Spoke 2 Network Security Groups
resource spoke2AppNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-spoke2-app-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowHTTP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowHTTPS'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowInternalCommunication'
        properties: {
          priority: 120
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: spoke2VNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

resource spoke2DataNsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: 'nsg-spoke2-data-${environment}'
  location: location
  tags: commonTags
  properties: {
    securityRules: [
      {
        name: 'AllowFromAppSubnet'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: spoke2AppSubnetAddressSpace
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'AllowFromHub'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: hubVNetAddressSpace[0]
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'DenyAllInbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// Route Tables
resource spoke1RouteTable 'Microsoft.Network/routeTables@2023-09-01' = {
  name: 'rt-spoke1-${environment}'
  location: location
  tags: commonTags
  properties: {
    routes: [
      {
        name: 'ToHub'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: '10.0.1.4'
        }
      }
    ]
  }
}

resource spoke2RouteTable 'Microsoft.Network/routeTables@2023-09-01' = {
  name: 'rt-spoke2-${environment}'
  location: location
  tags: commonTags
  properties: {
    routes: [
      {
        name: 'ToHub'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: '10.0.1.4'
        }
      }
    ]
  }
}

// VNet Peerings
resource hubToSpoke1Peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: hubVNet
  name: 'hub-to-spoke1'
  properties: {
    remoteVirtualNetwork: {
      id: spoke1VNet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
  }
}

resource spoke1ToHubPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: spoke1VNet
  name: 'spoke1-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVNet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

resource hubToSpoke2Peering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: hubVNet
  name: 'hub-to-spoke2'
  properties: {
    remoteVirtualNetwork: {
      id: spoke2VNet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: true
    useRemoteGateways: false
  }
}

resource spoke2ToHubPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-09-01' = {
  parent: spoke2VNet
  name: 'spoke2-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVNet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

// Outputs
output hubVNetName string = hubVNet.name
output hubVNetId string = hubVNet.id
output spoke1VNetName string = spoke1VNet.name
output spoke1VNetId string = spoke1VNet.id
output spoke2VNetName string = spoke2VNet.name
output spoke2VNetId string = spoke2VNet.id
output hubVNetAddressSpace array = hubVNet.properties.addressSpace.addressPrefixes
output spoke1VNetAddressSpace array = spoke1VNet.properties.addressSpace.addressPrefixes
output spoke2VNetAddressSpace array = spoke2VNet.properties.addressSpace.addressPrefixes
