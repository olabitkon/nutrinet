
## Overview

NutriNet is a blockchain-based system for tracking verified supplements and nutrients using the Stacks blockchain and Clarity smart contracts. This system provides transparency and verification for supplement authenticity, nutritional content, and supply chain tracking.

## Features

### Core Functionality
- **Supplement Registration**: Register verified supplements with detailed nutritional information
- **Batch Tracking**: Track supplement batches from production to consumer
- **User Profiles**: Maintain user consumption history and preferences
- **Verification System**: Verify supplement authenticity and quality
- **Nutrient Tracking**: Track individual nutrient content and daily values

### Key Components
1. **Supplement Management**: Add, update, and verify supplement products
2. **Batch Control**: Monitor production batches and expiration dates
3. **User System**: User registration and consumption tracking
4. **Verification Layer**: Third-party verification of supplements
5. **Analytics**: Track nutrient intake and supplement effectiveness

## Smart Contract Architecture

### Main Contract: `nutrinet-core.clar`
The core contract handles all primary functionality including:
- Supplement registration and management
- User profile management
- Batch tracking and verification
- Nutrient content validation
- Consumption history tracking

### Data Structures
- **Supplements**: Product information, nutritional content, verification status
- **Batches**: Production batch details, expiration dates, quantity
- **Users**: User profiles, consumption history, preferences
- **Verifications**: Third-party verification records
- **Nutrients**: Individual nutrient tracking and daily values

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Basic understanding of Clarity smart contracts

### Installation
1. Clone this repository
2. Install dependencies: `npm install`
3. Run tests: `clarinet test`
4. Check contract syntax: `clarinet check`

### Deployment
1. Configure your deployment settings in `settings/`
2. Deploy to testnet: `clarinet deploy --testnet`
3. Deploy to mainnet: `clarinet deploy --mainnet`

## Usage Examples

### Register a New Supplement
```clarity
(contract-call? .nutrinet-core register-supplement 
    "Vitamin D3 2000 IU"
    "High-quality Vitamin D3 supplement"
    u2000
    "IU"
    "vitamin-d3")
```

### Create Production Batch
```clarity
(contract-call? .nutrinet-core create-batch 
    u1 
    u1000 
    u1700000000 
    "ABC123")
```

### Record User Consumption
```clarity
(contract-call? .nutrinet-core record-consumption 
    u1 
    u1 
    u1650000000)
```

## Testing

Run the test suite with:
```bash
clarinet test
```

The tests cover:
- Supplement registration and management
- Batch creation and tracking
- User profile operations
- Consumption recording
- Verification processes

## Security Considerations

- All supplement registrations require authorized principals
- Batch creation is restricted to verified manufacturers
- User data is privacy-protected
- Verification requires multiple confirmations
- All operations include proper error handling

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests
4. Ensure `clarinet check` passes
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions or support, please open an issue on GitHub.

## Roadmap

- [ ] Integration with external verification APIs
- [ ] Mobile app for consumers
- [ ] Manufacturer dashboard
- [ ] Advanced analytics and reporting
- [ ] IoT device integration for real-time tracking
- [ ] Cross-chain compatibility