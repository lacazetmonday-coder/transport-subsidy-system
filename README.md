
## Overview

The Transport Subsidy System addresses the challenge of fairly distributing public transport subsidies by leveraging blockchain technology to ensure transparency, prevent fraud, and automate verification processes. The platform manages recipient enrollment, eligibility verification, subsidy allocation, and usage tracking.

## Core Features

### Recipient Management
- Register eligible recipients with demographic and income information
- Store verification status and eligibility criteria on-chain
- Track individual subsidy balances and usage history
- Support multiple recipient categories (students, seniors, low-income, disabled)

### Subsidy Distribution
- Automated allocation of monthly subsidies based on eligibility
- Configurable subsidy amounts per recipient category
- Batch distribution capabilities for administrative efficiency
- Real-time balance tracking and notifications

### Verification System
- Multi-tier verification levels for enhanced security
- Document hash storage for proof of eligibility
- Verifier role management for authorized personnel
- Time-bound eligibility periods with automatic expiration

### Usage Tracking
- Record transport usage events with timestamp and location
- Deduct subsidy amounts from recipient balances
- Generate usage reports for audit and analysis
- Prevent double-spending and fraudulent redemptions

### Administrative Controls
- Role-based access for system administrators
- Configure subsidy parameters and eligibility criteria
- Emergency pause functionality for security
- Statistical reporting and analytics

## Smart Contract Architecture

The system consists of a single comprehensive smart contract:

- **transport-subsidy**: Core contract managing all subsidy operations including recipient registration, verification, allocation, and usage tracking

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Standard**: SIP-010 compatible for potential token integration
- **Security**: Built-in access controls and verification mechanisms

## Data Structures

### Recipients
- Principal address
- Category (student, senior, low-income, disabled)
- Income level
- Verification status and level
- Current subsidy balance
- Total allocated and used amounts
- Registration and last activity timestamps

### Subsidy Allocations
- Monthly distribution records
- Category-specific amounts
- Distribution timestamps
- Administrative approval tracking

### Usage Events
- Transaction ID and timestamp
- Recipient principal
- Amount deducted
- Location/route information
- Verification method

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd transport-subsidy-system

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Usage Examples

### Register a New Recipient
```clarity
(contract-call? .transport-subsidy register-recipient 
    u1  ;; category: student
    u25000  ;; annual income
    0x1234...  ;; verification document hash
)
```

### Allocate Monthly Subsidy
```clarity
(contract-call? .transport-subsidy allocate-subsidy 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u5000000  ;; 50 STX subsidy amount
)
```

### Record Transport Usage
```clarity
(contract-call? .transport-subsidy use-subsidy 
    u1500000  ;; 15 STX fare
    "route-42-downtown"  ;; route identifier
)
```

## Security Considerations

- Only verified administrators can allocate subsidies
- Recipients must be verified before receiving allocations
- Usage requires sufficient balance and active eligibility
- Emergency pause mechanism for critical situations
- Immutable audit trail of all transactions

## Benefits

- **Transparency**: All subsidy allocations and usage are recorded on-chain
- **Fairness**: Automated verification ensures eligible recipients receive support
- **Efficiency**: Reduced administrative overhead through smart contract automation
- **Security**: Cryptographic verification prevents fraud and duplicate claims
- **Accountability**: Complete audit trail for regulatory compliance

## Future Enhancements

- Integration with transit operator systems
- Mobile application for recipient access
- Real-time balance notifications
- Geographic expansion support
- Analytics dashboard for policy makers

## License

MIT License

## Support

For technical support or questions, please open an issue in the repository.

# Blockchain-Based Public Transport Subsidy System

A decentralized platform for transparent and equitable distribution of government transport subsidies directly to eligible citizens, eliminating intermediaries and ensuring accountability.

## Overview

This smart contract system provides a trustless mechanism for governments to allocate and distribute public transport subsidies to verified citizens. The platform tracks eligibility, manages subsidy pools, processes claims, and maintains complete transparency of fund distribution.

## Core Features

### Government Administration
- Register transport authorities with administrative privileges
- Configure subsidy programs with allocation limits and eligibility criteria
- Fund subsidy pools with government resources
- Monitor real-time distribution statistics and utilization

### Citizen Management
- Register eligible citizens with verification status
- Track individual subsidy balances and claim history
- Set monthly allocation caps per citizen
- Maintain lifetime subsidy records

### Subsidy Distribution
- Automated monthly allocations based on eligibility
- Direct subsidy claims with usage validation
- Real-time balance updates and transaction logging
- Prevention of double-spending and fraud

### Transparency & Accountability
- Public audit trail of all transactions
- Real-time reporting of total subsidies distributed
- Individual citizen claim verification
- Government fund utilization tracking

## Technical Implementation

The contract uses Clarity's built-in security features to ensure:
- Only authorized government accounts can manage the system
- Citizens cannot claim more than their allocated subsidy
- All transactions are permanently recorded on-chain
- No intermediaries can intercept or redirect funds

## Data Structures

- **Transport Authorities**: Registered government entities with admin rights
- **Citizens**: Verified individuals with eligibility status and balances
- **Subsidy Programs**: Defined allocation rules and funding pools
- **Claim Records**: Complete history of all subsidy distributions

## Security Model

- Role-based access control (government admin vs citizen)
- Balance verification before disbursement
- Eligibility checks on every transaction
- Immutable audit logs for accountability

## Use Cases

1. Monthly transport allowance for low-income workers
2. Student transit subsidies for education access
3. Senior citizen mobility support programs
4. Disability transportation assistance
5. Rural connectivity subsidy schemes

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
clarinet check
clarinet test
```

### Deployment

Deploy to testnet or mainnet using standard Clarinet deployment workflows.

## Contract Functions

### Administrative Functions
- `initialize-authority`: Register government transport authority
- `fund-subsidy-pool`: Add funds to the subsidy allocation pool
- `set-monthly-allocation`: Configure per-citizen monthly limits
- `register-citizen`: Add verified citizen to the system

### Citizen Functions
- `claim-subsidy`: Request allocated subsidy amount
- `check-balance`: View available subsidy balance
- `view-claim-history`: Access personal transaction records

### Public Query Functions
- `get-total-distributed`: View aggregate subsidy distribution
- `get-citizen-status`: Check eligibility and balance
- `get-program-stats`: Monitor subsidy program metrics

## Benefits

- **Transparency**: Every transaction recorded on blockchain
- **Efficiency**: Direct transfer without intermediaries
- **Accountability**: Immutable audit trail for government oversight
- **Accessibility**: Citizens access subsidies directly via blockchain
- **Security**: Cryptographic verification prevents fraud
- **Real-time**: Instant visibility into fund allocation and usage

## License

MIT License
