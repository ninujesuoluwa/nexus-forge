# NexusForge

[![License](https://img.shields.io/badge/license-ISC-blue.svg)](LICENSE)
[![Clarity](https://img.shields.io/badge/clarity-v3-purple.svg)](https://clarity-lang.org/)
[![Stacks](https://img.shields.io/badge/stacks-blockchain-orange.svg)](https://stacks.co/)

> **Advanced Bitcoin-Native NFT Ecosystem**

NexusForge revolutionizes digital asset ownership through Bitcoin's unshakeable foundation, introducing collateral-backed NFT creation, dynamic yield farming, and frictionless asset fragmentation for the next generation of decentralized ownership.

## 🚀 Overview

Built on the bedrock of Bitcoin's security through Stacks, NexusForge represents a paradigm shift in digital asset management. The protocol enables creators and collectors to mint premium NFTs backed by STX collateral, ensuring intrinsic value preservation. Through innovative staking mechanics, asset holders generate passive income while maintaining full ownership rights.

### Core Innovation Areas

- **Collateral-Secured Minting**: Dynamic ratio adjustments with 150% over-collateralization
- **Autonomous Yield Distribution**: Block-height based calculations with 0.5% APY
- **Granular Fractional Ownership**: Seamless share transfers and democratized access
- **Zero-Slippage Marketplace**: Integrated trading with automated fee collection (0.25%)
- **Enterprise-Grade Security**: Multi-layer validation with Bitcoin-anchored consensus
- **Bitcoin-Native Architecture**: Leveraging Stacks consensus for maximum security

## 📋 Table of Contents

- [Features](#-features)
- [Architecture](#-architecture)
- [Installation](#-installation)
- [Usage](#-usage)
- [API Reference](#-api-reference)
- [Testing](#-testing)
- [Deployment](#-deployment)
- [Contributing](#-contributing)
- [Security](#-security)
- [License](#-license)

## ✨ Features

### NFT Management

- **Collateral-Backed Minting**: All NFTs require STX collateral for intrinsic value
- **Secure Transfers**: Comprehensive validation and overflow protection
- **Metadata Management**: URI validation and immutable storage

### Marketplace Operations

- **Integrated Trading**: Built-in marketplace with automated fee distribution
- **Price Discovery**: Dynamic pricing with zero-slippage execution
- **Listing Management**: Activate/deactivate NFT sales seamlessly

### Fractional Ownership

- **Share Distribution**: Granular fractional ownership with atomic transfers
- **Access Democratization**: Lower barriers to high-value asset ownership
- **Portfolio Management**: Track and manage fractional positions

### Yield Generation

- **Staking Rewards**: Generate passive income through NFT staking
- **Automated Distribution**: Block-height based reward calculations
- **Compound Growth**: Reinvestment capabilities for maximized returns

## 🏗 Architecture

### Smart Contract Structure

```text
NexusForge Contract
├── Constants & Error Definitions
├── Protocol Configuration
├── Core Data Structures
│   ├── Token Registry
│   ├── Marketplace Listings
│   ├── Fractional Ownership
│   └── Staking Rewards
├── Utility Functions
├── NFT Operations
├── Marketplace Functions
├── Fractional Ownership
├── Yield Generation
└── Query Interface
```

### Key Data Structures

#### Tokens Map

```clarity
{
  owner: principal,
  uri: (string-ascii 256),
  collateral: uint,
  is-staked: bool,
  stake-timestamp: uint,
  fractional-shares: uint,
}
```

#### Marketplace Listings

```clarity
{
  price: uint,
  seller: principal,
  active: bool,
}
```

#### Fractional Share Registry

```clarity
{
  token-id: uint,
  owner: principal,
} -> { shares: uint }
```

## 🛠 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli)

### Setup

1. **Clone the repository**

   ```bash
   git clone https://github.com/ninujesuoluwa/nexus-forge.git
   cd nexus-forge
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Verify installation**

   ```bash
   clarinet check
   ```

## 🎯 Usage

### Minting NFTs

```clarity
;; Mint a new NFT with collateral backing
(contract-call? .nexus-forge mint-nft 
  "https://example.com/metadata.json" 
  u1000000) ;; 1 STX collateral
```

### Marketplace Trading

```clarity
;; List NFT for sale
(contract-call? .nexus-forge list-nft u1 u5000000) ;; 5 STX price

;; Purchase listed NFT
(contract-call? .nexus-forge purchase-nft u1)
```

### Staking for Rewards

```clarity
;; Stake NFT to earn yield
(contract-call? .nexus-forge stake-nft u1)

;; Unstake and claim rewards
(contract-call? .nexus-forge unstake-nft u1)
```

### Fractional Share Management

```clarity
;; Transfer fractional shares
(contract-call? .nexus-forge transfer-shares 
  u1 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  u100)
```

## 📚 API Reference

### Core Functions

#### `mint-nft`

Mints a new NFT with collateral backing.

**Parameters:**

- `uri` (string-ascii 256): Metadata URI
- `collateral` (uint): STX collateral amount

**Returns:** `(response uint uint)` - Token ID or error

#### `transfer-nft`

Transfers NFT ownership securely.

**Parameters:**

- `token-id` (uint): NFT identifier
- `recipient` (principal): New owner

**Returns:** `(response bool uint)` - Success or error

#### `stake-nft`

Stakes NFT for yield generation.

**Parameters:**

- `token-id` (uint): NFT identifier

**Returns:** `(response bool uint)` - Success or error

### Query Functions

#### `get-token-info`

Retrieves comprehensive NFT data.

**Parameters:**

- `token-id` (uint): NFT identifier

**Returns:** NFT metadata or none

#### `calculate-rewards`

Calculates current staking rewards.

**Parameters:**

- `token-id` (uint): NFT identifier

**Returns:** `(response uint uint)` - Reward amount or error

### Configuration Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `min-collateral-ratio` | 150% | Minimum collateral requirement |
| `protocol-fee` | 0.25% | Marketplace transaction fee |
| `yield-rate` | 0.5% | Annual staking reward rate |

## 🧪 Testing

### Run Test Suite

```bash
# Run all tests
npm test

# Run with coverage report
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Structure

```text
tests/
├── nexus-forge.test.ts     # Main contract tests
├── integration/            # Integration test scenarios
├── utils/                  # Test utilities
└── fixtures/               # Test data and mocks
```

### Key Test Scenarios

- **Minting Validation**: Collateral requirements and URI validation
- **Transfer Security**: Ownership validation and recipient checks
- **Marketplace Operations**: Listing, purchasing, and fee distribution
- **Staking Mechanics**: Reward calculations and distribution
- **Fractional Ownership**: Share transfers and balance tracking
- **Error Handling**: Comprehensive error scenario coverage

## 🚀 Deployment

### Local Development

```bash
# Start local blockchain
clarinet console

# Deploy contract
(contract-call? .nexus-forge mint-nft "test-uri" u1000000)
```

### Testnet Deployment

1. **Configure environment**

   ```bash
   # Update settings/Testnet.toml with your configuration
   ```

2. **Deploy to testnet**

   ```bash
   clarinet deployment generate --testnet
   clarinet deployment apply -p testnet
   ```

### Mainnet Deployment

```bash
# Production deployment
clarinet deployment generate --mainnet
clarinet deployment apply -p mainnet
```

## 🔐 Security

### Security Features

- **Overflow Protection**: Safe arithmetic operations throughout
- **Input Validation**: Comprehensive parameter checking
- **Access Control**: Owner-only functions with multi-layer validation
- **Collateral Management**: Secure escrow with automated calculations
- **Atomic Operations**: Transaction safety with rollback capabilities

### Best Practices

- Always validate collateral requirements before minting
- Verify NFT ownership before transfers or staking operations
- Use safe arithmetic operations for financial calculations
- Implement proper error handling in client applications
- Regularly audit smart contract interactions

### Known Considerations

- Staking rewards are calculated based on block height
- Fractional shares must be managed carefully to prevent overflow
- Protocol fees are automatically deducted from marketplace transactions
- Collateral requirements may be adjusted by contract owner

## 🤝 Contributing

We welcome contributions to NexusForge! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

### Code Standards

- Follow Clarity best practices
- Include comprehensive test coverage
- Document all public functions
- Use meaningful variable names
- Implement proper error handling

## 📜 License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

## 🔗 Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/docs/clarity)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Stacks Blockchain Explorer](https://explorer.stacks.co/)
