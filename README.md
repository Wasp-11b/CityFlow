# CityFlow

Urbanization tracking protocol minting synthetic tokens tied to global megacity expansion, smart infrastructure, and metropolitan development indices.

## Overview

CityFlow is a Clarity smart contract built on the Stacks blockchain that creates synthetic tokens representing urbanization growth across global megacities. The protocol tracks metropolitan development indices and mints CITY tokens based on real-world urbanization metrics including infrastructure development, smart city initiatives, and expansion rates.

## Features

- **Megacity Registry**: Track and manage multiple global megacities with comprehensive development metrics
- **Synthetic Token Minting**: Mint CITY tokens based on composite development indices calculated from infrastructure, smart city adoption, and expansion rates
- **City Staking**: Stake CITY tokens on specific cities to express confidence in their urban development trajectory
- **Authorized Data Providers**: Multi-signature authorization system for trusted data providers to update city metrics
- **Development Index Calculation**: Weighted algorithm combining infrastructure (40%), smart city metrics (40%), and expansion rates (20%)
- **Supply Management**: Maximum supply cap of 100 million tokens with 6 decimal precision
- **Emergency Controls**: Pausable contract functionality and city deactivation mechanisms
- **SIP-010 Compatible**: Full fungible token standard implementation for seamless integration

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Clarity Version**: 3
- **Contract Standard**: SIP-010 Fungible Token

### Token Details
- **Name**: CityFlow Token
- **Symbol**: CITY
- **Decimals**: 6
- **Max Supply**: 100,000,000 CITY (100,000,000,000,000 base units)
- **Minimum Development Index**: 50/100 (required for minting)

### Development Index Components
- Infrastructure Index: 40% weight (0-100 scale)
- Smart City Index: 40% weight (0-100 scale)
- Expansion Rate: 20% weight (percentage growth)

### Key Constants
```clarity
min-development-index: 50
max-supply: 100000000000000
base-mint-rate: 1000 tokens per index point
```

## Installation

### Prerequisites

1. Install Clarinet (Clarity development environment):
```bash
# macOS
brew install clarinet

# Linux/Windows
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.7.0/clarinet-linux-x64.tar.gz | tar xz
```

2. Clone the repository:
```bash
git clone <repository-url>
cd CityFlow
```

3. Navigate to the contract directory:
```bash
cd CityFlow_contract
```

### Development Setup

1. Check contract syntax:
```bash
clarinet check
```

2. Run tests:
```bash
clarinet test
```

3. Start local development console:
```bash
clarinet console
```

## Usage Examples

### Registering a New City

Only the contract owner can register cities:

```clarity
(contract-call? .CityFlow register-city
    u1                              ;; city-id
    "Tokyo"                         ;; name
    u37400000                       ;; population
    u85                             ;; infrastructure-index (0-100)
    u92                             ;; smart-city-index (0-100)
    u3                              ;; expansion-rate (percentage)
)
```

### Updating City Metrics

Authorized data providers or contract owner can update metrics:

```clarity
(contract-call? .CityFlow update-city-metrics
    u1                              ;; city-id
    u87                             ;; infrastructure-index
    u94                             ;; smart-city-index
    u4                              ;; expansion-rate
    u37500000                       ;; population
)
```

### Minting CITY Tokens

Any user can mint tokens based on city development index:

```clarity
(contract-call? .CityFlow mint-city-tokens u1)
;; Returns: (ok u68000) - minted amount based on development index
```

### Staking on a City

Stake CITY tokens to express confidence in a city's development:

```clarity
(contract-call? .CityFlow stake-on-city u1 u10000)
```

### Unstaking from a City

Withdraw staked tokens:

```clarity
(contract-call? .CityFlow unstake-from-city u1 u5000)
```

### Transferring Tokens

Standard token transfer:

```clarity
(contract-call? .CityFlow transfer u1000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**initialize**
```clarity
(define-public (initialize))
```
Initialize the contract. Can only be called once by the contract owner.

**register-city**
```clarity
(define-public (register-city (city-id uint) (name (string-ascii 50)) (population uint)
    (infrastructure-index uint) (smart-city-index uint) (expansion-rate uint)))
```
Register a new megacity in the protocol. Owner only.

**add-provider**
```clarity
(define-public (add-provider (provider principal)))
```
Authorize a data provider to update city metrics. Owner only.

**remove-provider**
```clarity
(define-public (remove-provider (provider principal)))
```
Revoke authorization from a data provider. Owner only.

**set-paused**
```clarity
(define-public (set-paused (paused bool)))
```
Pause or unpause contract operations. Owner only.

**deactivate-city**
```clarity
(define-public (deactivate-city (city-id uint)))
```
Deactivate a city to prevent further token minting. Owner only.

#### Data Management Functions

**update-city-metrics**
```clarity
(define-public (update-city-metrics (city-id uint) (infrastructure-index uint)
    (smart-city-index uint) (expansion-rate uint) (population uint)))
```
Update development metrics for a registered city. Authorized providers or owner only.

#### Token Functions

**mint-city-tokens**
```clarity
(define-public (mint-city-tokens (city-id uint)))
```
Mint CITY tokens based on the city's current development index. Anyone can call.
- Requires development index >= 50
- Respects maximum supply cap
- Amount minted = development-index * base-mint-rate

**stake-on-city**
```clarity
(define-public (stake-on-city (city-id uint) (amount uint)))
```
Stake CITY tokens on a specific city. Tokens are transferred to contract custody.

**unstake-from-city**
```clarity
(define-public (unstake-from-city (city-id uint) (amount uint)))
```
Withdraw staked tokens from a city back to the user's wallet.

**transfer**
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal)))
```
Transfer CITY tokens between addresses. Standard SIP-010 transfer.

### Read-Only Functions

**get-city-info**
```clarity
(define-read-only (get-city-info (city-id uint)))
```
Retrieve complete information about a registered city.

**get-city-token-supply**
```clarity
(define-read-only (get-city-token-supply (city-id uint)))
```
Get total tokens minted for a specific city.

**get-user-stake**
```clarity
(define-read-only (get-user-stake (user principal) (city-id uint)))
```
Query a user's stake in a specific city.

**get-balance**
```clarity
(define-read-only (get-balance (account principal)))
```
Get CITY token balance for an address.

**get-total-supply**
```clarity
(define-read-only (get-total-supply))
```
Get total supply of CITY tokens in circulation.

**calculate-development-index**
```clarity
(define-read-only (calculate-development-index (city-id uint)))
```
Calculate composite development index for a city using weighted formula.

**calculate-mint-amount**
```clarity
(define-read-only (calculate-mint-amount (development-index uint)))
```
Calculate token mint amount for a given development index.

**is-authorized-provider**
```clarity
(define-read-only (is-authorized-provider (provider principal)))
```
Check if an address is an authorized data provider.

**is-paused**
```clarity
(define-read-only (is-paused))
```
Check if the contract is currently paused.

**get-total-cities**
```clarity
(define-read-only (get-total-cities))
```
Get the total number of cities tracked by the protocol.

**get-name / get-symbol / get-decimals / get-token-uri**
Standard SIP-010 token metadata functions.

## Deployment Guide

### Local Deployment (Devnet)

1. Configure deployment settings in `settings/Devnet.toml`

2. Deploy using Clarinet:
```bash
clarinet integrate
```

3. Interact with contract in Clarinet console:
```bash
clarinet console
```

### Testnet Deployment

1. Update `settings/Testnet.toml` with your deployer address

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Initialize the contract:
```clarity
(contract-call? '<deployer>.CityFlow initialize)
```

4. Register initial cities and authorize data providers

### Mainnet Deployment

1. Audit contract thoroughly before mainnet deployment

2. Update `settings/Mainnet.toml` with production configuration

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Execute post-deployment checklist:
   - Initialize contract
   - Register initial megacities
   - Authorize trusted data providers
   - Verify all access controls
   - Test minting functionality
   - Monitor initial transactions

## Security Notes

### Access Control

- **Contract Owner**: Designated at deployment time (tx-sender). Has exclusive rights to:
  - Register new cities
  - Add/remove authorized data providers
  - Pause/unpause contract
  - Deactivate cities

- **Authorized Providers**: Trusted entities that can update city metrics
  - Should be carefully vetted before authorization
  - Can only update metrics, not register cities
  - Owner can revoke authorization at any time

### Security Features

1. **Input Validation**: All indices validated against 0-100 scale
2. **Supply Cap**: Maximum supply enforced to prevent inflation
3. **Minimum Development Index**: Cities must meet threshold (50/100) for minting
4. **Pausability**: Emergency stop mechanism for contract operations
5. **City Deactivation**: Ability to disable problematic cities
6. **Sender Verification**: Transfer function validates sender authorization
7. **Balance Checks**: Staking and transfers verify sufficient balances

### Best Practices

1. **Data Provider Management**:
   - Use multi-signature wallets for authorized providers
   - Implement off-chain verification before updating metrics
   - Regular audits of provider activity

2. **City Registration**:
   - Verify city data accuracy before registration
   - Use unique city IDs to prevent conflicts
   - Document data sources for transparency

3. **Token Minting**:
   - Monitor minting patterns for anomalies
   - Implement rate limiting in front-end applications
   - Track total supply against maximum cap

4. **Staking Operations**:
   - Educate users about staking mechanics
   - Consider implementing minimum stake periods
   - Monitor contract token balance

### Known Considerations

- Contract owner has significant privileges - implement multi-sig control for production
- Development indices are subjective - ensure trusted and diverse data provider network
- No built-in cooldown periods for minting - may want to implement at application layer
- Staking does not generate rewards - consider adding staking incentives in future versions
- City metrics are not automatically validated - rely on trusted data providers
- No built-in dispute resolution mechanism for incorrect data

### Audit Recommendations

Before mainnet deployment:
1. Conduct professional smart contract audit
2. Test all edge cases and error conditions
3. Verify calculation accuracy for development indices
4. Test maximum supply enforcement
5. Validate access control mechanisms
6. Simulate various attack vectors
7. Review gas optimization opportunities
8. Test integration with Stacks ecosystem tools

## Data Schema

### Cities Map
```clarity
{
    city-id: uint,
    name: (string-ascii 50),
    population: uint,
    infrastructure-index: uint,      // 0-100
    smart-city-index: uint,          // 0-100
    expansion-rate: uint,            // percentage
    registered-block: uint,
    last-updated: uint,
    active: bool
}
```

### City Token Supply Map
```clarity
{
    city-id: uint,
    minted-amount: uint
}
```

### User City Stakes Map
```clarity
{
    user: principal,
    city-id: uint,
    staked-amount: uint,
    stake-block: uint
}
```

### Authorized Providers Map
```clarity
{
    provider: principal,
    authorized: bool
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner privileges |
| u101 | err-not-authorized | Sender not authorized for this action |
| u102 | err-city-not-found | City ID does not exist |
| u103 | err-city-already-exists | City ID already registered |
| u104 | err-invalid-value | Invalid parameter value provided |
| u105 | err-insufficient-balance | Insufficient token balance |
| u106 | err-index-too-low | Development index below minimum threshold |
| u107 | err-paused | Contract is paused |

## Development Roadmap

### Phase 1: Core Protocol (Current)
- Basic city registration and tracking
- Token minting based on development indices
- Staking mechanism

### Phase 2: Enhanced Features
- Staking rewards mechanism
- City comparison and ranking system
- Historical data tracking
- Event emission for off-chain indexing

### Phase 3: Governance
- Decentralized governance for city registration
- Community voting on data provider authorization
- Protocol parameter adjustments via governance

### Phase 4: Integrations
- Oracle integration for automated metric updates
- Cross-chain bridge support
- DeFi protocol integrations
- NFT badges for city milestones

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

See LICENSE file for details.

## Contact and Support

For questions, issues, or suggestions:
- GitHub Issues: Use for bug reports and feature requests
- Documentation: Check contract inline comments for detailed function specifications

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. CityFlow leverages the security and Bitcoin-finality of Stacks to create a transparent urbanization tracking protocol.
