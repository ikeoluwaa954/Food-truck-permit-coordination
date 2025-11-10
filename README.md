# Food Truck Permit Coordination System

A blockchain-based platform for managing mobile vendor operations, location permits, health inspections, route scheduling, and event coordination for food trucks.

## Overview

The Food Truck Permit Coordination System provides a decentralized solution for food truck operators to manage their business compliance, permitting, and operational logistics. This platform ensures transparency, accountability, and efficient coordination between food truck operators, city authorities, and event organizers.

## Core Features

### Permit Management
- Location-based permit registration and tracking
- Automated permit expiration monitoring
- Multi-location permit support
- Permit renewal workflows

### Health Inspection Tracking
- Inspection scheduling and documentation
- Compliance status monitoring
- Violation tracking and resolution
- Inspector assignment and verification

### Route Scheduling
- Daily route planning and optimization
- Location conflict resolution
- Time slot management
- Route history tracking

### Event Coordination
- Event booking and registration
- Capacity management
- Fee calculation and payment tracking
- Event organizer verification

### Compliance Management
- Real-time compliance status
- Automated alerts for expiring permits
- Violation history
- Regulatory requirement tracking

## Smart Contract Architecture

### food-truck-permit-manager.clar

The main contract handles all core functionality:

#### Data Structures
- **Food Truck Registry**: Operator information, truck details, and owner verification
- **Permit Records**: Location permits with validity periods and status
- **Inspection Records**: Health inspection results and compliance tracking
- **Route Schedules**: Daily route plans with time slots and locations
- **Event Bookings**: Event participation and coordination details

#### Key Functions
- Truck registration and profile management
- Permit application and approval
- Inspection scheduling and recording
- Route planning and conflict checking
- Event booking and coordination
- Compliance verification and reporting

## Technical Specifications

### Built With
- **Language**: Clarity
- **Framework**: Clarinet
- **Blockchain**: Stacks
- **Standard**: SIP-009 (Trait compliance for extensibility)

### Data Types
- Principal (for identity management)
- UInt (for IDs, timestamps, fees)
- String-ascii (for names, descriptions)
- String-utf8 (for detailed information)
- Bool (for status flags)

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/ikeoluwaa954/Food-truck-permit-coordination.git

# Navigate to project directory
cd Food-truck-permit-coordination

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Configuration

The project includes configuration files for different networks:
- `settings/Devnet.toml` - Local development
- `settings/Testnet.toml` - Testnet deployment
- `settings/Mainnet.toml` - Production deployment

## Usage Examples

### Register a Food Truck
```clarity
(contract-call? .food-truck-permit-manager register-truck "Taco Express" "Authentic Mexican Cuisine")
```

### Apply for Location Permit
```clarity
(contract-call? .food-truck-permit-manager apply-permit u1 "Downtown Plaza" u30)
```

### Schedule Health Inspection
```clarity
(contract-call? .food-truck-permit-manager schedule-inspection u1 u1735689600)
```

### Book Event Participation
```clarity
(contract-call? .food-truck-permit-manager book-event u1 "City Food Festival" u1735776000 u50000000)
```

## Security Considerations

- Owner-only functions protected with `asserts!` checks
- Permit validity verification before operations
- Inspection compliance requirements enforced
- Event capacity limits respected
- Duplicate booking prevention

## Testing

Run the test suite:
```bash
clarinet test
```

Tests cover:
- Truck registration flows
- Permit application and approval
- Inspection scheduling and recording
- Route conflict detection
- Event booking validation
- Compliance checking

## Deployment

### Testnet Deployment
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

### Mainnet Deployment
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

## Roadmap

- [ ] Multi-city support with jurisdiction-specific rules
- [ ] Integration with payment processors
- [ ] Mobile app for real-time updates
- [ ] Automated route optimization algorithms
- [ ] Customer review and rating system
- [ ] Integration with health department APIs
- [ ] NFT-based permit badges
- [ ] DAO governance for policy updates

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact: ikeoluwaa954@gmail.com

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiro Systems for Clarinet development tools
- Food truck operator community for requirements input
- Local government agencies for regulatory guidance

---

**Built with ❤️ for the mobile food vendor community**
