## Overview

The Digital Inheritance System provides a trustless, transparent mechanism for handling estate planning on the blockchain. Users can create digital wills that specify how their assets should be distributed among beneficiaries, with built-in verification processes to ensure legitimate transfers.

## Core Features

### Will Creation and Management
- Create comprehensive digital wills with multiple beneficiaries
- Define percentage-based allocation of assets
- Set activation conditions and verification requirements
- Update or revoke wills at any time while active
- Lock wills to prevent unauthorized modifications

### Beneficiary Management
- Add multiple beneficiaries with custom allocations
- Assign unique identifiers to each beneficiary
- Update beneficiary information and shares
- Remove beneficiaries before will activation
- View complete beneficiary lists and details

### Verification System
- Multi-oracle verification process
- Designated verifiers confirm account holder status
- Threshold-based activation (majority consensus)
- Time-locked verification periods
- Protection against fraudulent claims

### Asset Distribution
- Automatic distribution based on predefined shares
- Proportional allocation among beneficiaries
- Batch processing for multiple beneficiaries
- Transparent tracking of all distributions
- Claim-based withdrawal system for beneficiaries

## How It Works

1. **Will Setup**: Account holder creates a will, specifying total assets and verification requirements
2. **Beneficiary Registration**: Add beneficiaries with their respective share percentages
3. **Verification Process**: Designated verifiers submit confirmations when conditions are met
4. **Activation**: Once verification threshold is reached, the will becomes active
5. **Distribution**: Beneficiaries can claim their allocated shares
6. **Completion**: System tracks all claims until full distribution is complete

## Contract Functions

### Administrative Functions
- `create-will` - Initialize a new digital will
- `update-will-amount` - Modify total asset amount
- `add-verifier` - Designate trusted verification sources
- `lock-will` - Prevent further modifications
- `revoke-will` - Cancel an inactive will

### Beneficiary Functions
- `add-beneficiary` - Register a new beneficiary
- `update-beneficiary-share` - Modify allocation percentages
- `remove-beneficiary` - Remove a beneficiary before activation
- `claim-inheritance` - Withdraw allocated assets

### Verification Functions
- `submit-verification` - Verifiers confirm account holder status
- `check-activation-status` - Verify if threshold is met
- `activate-will` - Trigger asset distribution process

### Query Functions
- `get-will-details` - Retrieve complete will information
- `get-beneficiary-info` - View specific beneficiary data
- `get-total-beneficiaries` - Count registered beneficiaries
- `get-verification-count` - Check verification progress
- `calculate-beneficiary-amount` - Compute individual allocations

## Security Features

- Only will creator can modify before activation
- Multi-signature verification requirement
- Time-based lockout periods
- Immutable records after activation
- Transparent audit trail for all operations
- Protection against double-claiming

## Use Cases

- Estate planning for cryptocurrency holders
- Business succession planning
- Family asset distribution
- Trust fund management
- Emergency asset recovery protocols

## Technical Details

- Built with Clarity smart contract language
- Deployed on Stacks blockchain
- Deterministic asset distribution
- Gas-optimized operations
- Comprehensive error handling

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity

### Installation

```bash
clarinet check
clarinet test
```

### Configuration

Edit `Clarinet.toml` to customize deployment settings for different networks (Devnet, Testnet, Mainnet).

## Testing

Run comprehensive test suite:

```bash
clarinet test
```

Check contract syntax:

```bash
clarinet check
```

## Project Structure

```
digital-inheritance-system/
├── contracts/
│   └── digital-inheritance.clar
├── tests/
│   └── digital-inheritance_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT License

## Support

For questions or issues, please refer to the Clarinet documentation or Stacks community resources.
