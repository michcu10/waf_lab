# Hub and Spoke Network Architecture Diagram

```
                                    Internet
                                       │
                                       ▼
                                ┌─────────────┐
                                │   DMZ       │
                                │  (10.0.3.0/24) │
                                └─────────────┘
                                       │
                                       ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              HUB VNET (10.0.0.0/16)                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐        │
│  │  Gateway    │  │  Firewall   │  │ Management  │  │    DMZ      │        │
│  │ (10.0.0.0/27) │  │ (10.0.1.0/26) │  │ (10.0.2.0/24) │  │ (10.0.3.0/24) │        │
│  └─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘        │
│         │                │                │                │                │
│         │                │                ▼                ▼                │
│         │                │         ┌─────────────┐  ┌─────────────┐        │
│         │                │         │   NSG       │  │   NSG       │        │
│         │                │         │ (Management)│  │   (DMZ)     │        │
│         │                │         └─────────────┘  └─────────────┘        │
└─────────────────────────────────────────────────────────────────────────────┘
         │                                    │
         │                                    │
         ▼                                    ▼
┌─────────────────────┐              ┌─────────────────────┐
│   SPOKE 1 VNET      │              │   SPOKE 2 VNET      │
│   (10.1.0.0/16)     │              │   (10.2.0.0/16)     │
│                     │              │                     │
│  ┌─────────────┐    │              │  ┌─────────────┐    │
│  │ Application │    │              │  │ Application │    │
│  │ (10.1.0.0/24) │    │              │  │ (10.2.0.0/24) │    │
│  └─────────────┘    │              │  └─────────────┘    │
│         │           │              │         │           │
│         ▼           │              │         ▼           │
│  ┌─────────────┐    │              │  ┌─────────────┐    │
│  │     NSG     │    │              │  │     NSG     │    │
│  │  (App)      │    │              │  │  (App)      │    │
│  └─────────────┘    │              │  └─────────────┘    │
│         │           │              │         │           │
│         ▼           │              │         ▼           │
│  ┌─────────────┐    │              │  ┌─────────────┐    │
│  │     Data    │    │              │  │     Data    │    │
│  │ (10.1.1.0/24) │    │              │  │ (10.2.1.0/24) │    │
│  └─────────────┘    │              │  └─────────────┘    │
│         │           │              │         │           │
│         ▼           │              │         ▼           │
│  ┌─────────────┐    │              │  ┌─────────────┐    │
│  │     NSG     │    │              │  │     NSG     │    │
│  │  (Data)     │    │              │  │  (Data)     │    │
│  └─────────────┘    │              │  └─────────────┘    │
│         │           │              │         │           │
│         ▼           │              │         ▼           │
│  ┌─────────────┐    │              │  ┌─────────────┐    │
│  │ Route Table │    │              │  │ Route Table │    │
│  │ (To Hub)    │    │              │  │ (To Hub)    │    │
│  └─────────────┘    │              │  └─────────────┘    │
└─────────────────────┘              └─────────────────────┘
```

## Network Flow

### Traffic Patterns:
1. **Internet → DMZ**: Public traffic to web services
2. **DMZ → Hub**: Internal traffic from DMZ to hub services
3. **Hub → Spokes**: Management and monitoring traffic
4. **Spokes → Hub**: All external traffic routed through hub
5. **Spoke ↔ Spoke**: Traffic between spokes goes through hub

### Security Zones:
- **DMZ**: Public-facing services (HTTP/HTTPS only)
- **Management**: Administrative access (RDP/SSH from hub)
- **Application**: Business application workloads
- **Data**: Database and storage workloads

### Key Features:
- **Centralized Security**: All traffic flows through hub for inspection
- **Network Segmentation**: Isolated subnets with specific NSG rules
- **Route Control**: Spokes route all traffic through hub gateway
- **Scalability**: Easy to add new spokes without hub changes
- **Management**: Centralized management and monitoring in hub

## Subnet Details

### Hub VNet (10.0.0.0/16)
| Subnet | Address Range | Purpose | NSG Rules |
|--------|---------------|---------|-----------|
| GatewaySubnet | 10.0.0.0/27 | VPN/ExpressRoute Gateway | No NSG (Azure limitation) |
| AzureFirewallSubnet | 10.0.1.0/26 | Azure Firewall | No NSG (Azure limitation) |
| ManagementSubnet | 10.0.2.0/24 | Management tools | RDP/SSH from hub VNet |
| DMZSubnet | 10.0.3.0/24 | Public-facing services | HTTP/HTTPS from internet |

### Spoke 1 VNet (10.1.0.0/16)
| Subnet | Address Range | Purpose | NSG Rules |
|--------|---------------|---------|-----------|
| ApplicationSubnet | 10.1.0.0/24 | Application workloads | HTTP/HTTPS from hub, internal communication |
| DataSubnet | 10.1.1.0/24 | Data tier workloads | Traffic from app subnet and hub |

### Spoke 2 VNet (10.2.0.0/16)
| Subnet | Address Range | Purpose | NSG Rules |
|--------|---------------|---------|-----------|
| ApplicationSubnet | 10.2.0.0/24 | Application workloads | HTTP/HTTPS from hub, internal communication |
| DataSubnet | 10.2.1.0/24 | Data tier workloads | Traffic from app subnet and hub |

## VNet Peering Configuration

### Hub ↔ Spoke 1
- **Hub → Spoke 1**: Allow gateway transit
- **Spoke 1 → Hub**: Use remote gateways

### Hub ↔ Spoke 2
- **Hub → Spoke 2**: Allow gateway transit
- **Spoke 2 → Hub**: Use remote gateways

### Benefits
- **Centralized Routing**: All spoke traffic routes through hub
- **Security Control**: Traffic inspection and filtering at hub
- **Cost Optimization**: Shared gateway resources
- **Simplified Management**: Single point of control for network policies
