# CityFlow Smart Contract

## Overview
CityFlow is an urbanization tracking protocol that mints synthetic tokens (CITY tokens) tied to global megacity expansion, smart infrastructure, and metropolitan development indices.

## Contract Details
- **Token Name:** CityFlow Token
- **Token Symbol:** CITY
- **Decimals:** 6
- **Max Supply:** 100,000,000 CITY tokens
- **Blockchain:** Stacks
- **Language:** Clarity v3

## Key Features

### 1. Megacity Registry
- Track unlimited megacities with unique IDs
- Store comprehensive city metrics:
  - Population
  - Infrastructure Index (0-100)
  - Smart City Index (0-100)
  - Expansion Rate (percentage)
  - Registration and update timestamps
  - Active/inactive status

### 2. Synthetic Token Minting
- Mint CITY tokens based on composite development index
- Development index calculated as weighted average:
  - 40% Infrastructure Index
  - 40% Smart City Index
  - 20% Expansion Rate
- Minimum development index of 50 required for minting
- Mint amount = Development Index × Base Mint Rate (1000)

### 3. Staking Mechanism
- Users can stake CITY tokens on specific cities
- Track staking amounts and block heights
- Unstake with full amount tracking

### 4. Access Control
- Contract owner controls city registration and deactivation
- Authorized data providers can update city metrics
- Owner can add/remove data providers
- Emergency pause functionality

## Public Functions

### Admin Functions
- `initialize()` - Initialize contract (owner only)
- `register-city()` - Register a new megacity (owner only)
- `update-city-metrics()` - Update city development indices (owner/authorized providers)
- `add-provider()` - Authorize data provider (owner only)
- `remove-provider()` - Remove data provider authorization (owner only)
- `set-paused()` - Pause/unpause contract (owner only)
- `deactivate-city()` - Deactivate a city (owner only)

### User Functions
- `mint-city-tokens()` - Mint tokens based on city development index
- `stake-on-city()` - Stake tokens on a specific city
- `unstake-from-city()` - Unstake tokens from a city
- `transfer()` - Transfer CITY tokens between users

## Read-Only Functions
- `get-city-info()` - Get complete city information
- `get-city-token-supply()` - Get total tokens minted for a city
- `get-user-stake()` - Get user's stake in a specific city
- `get-balance()` - Get CITY token balance
- `get-total-supply()` - Get total token supply
- `is-paused()` - Check if contract is paused
- `get-total-cities()` - Get total number of tracked cities
- `is-authorized-provider()` - Check if address is authorized provider
- `calculate-development-index()` - Calculate composite development index
- `calculate-mint-amount()` - Calculate token mint amount
- `get-name()` - Get token name
- `get-symbol()` - Get token symbol
- `get-decimals()` - Get token decimals
- `get-token-uri()` - Get token metadata URI

## Error Codes
- `u100` - Owner only operation
- `u101` - Not authorized
- `u102` - City not found
- `u103` - City already exists
- `u104` - Invalid value
- `u105` - Insufficient balance
- `u106` - Development index too low
- `u107` - Contract paused

## Usage Example

### Register a City (Owner)
```clarity
(contract-call? .CityFlow register-city
  u1
  "Tokyo"
  u37400000
  u85
  u92
  u3)
```

### Mint Tokens
```clarity
(contract-call? .CityFlow mint-city-tokens u1)
```

### Stake Tokens
```clarity
(contract-call? .CityFlow stake-on-city u1 u10000)
```

## Development Status
✅ Contract compiled successfully
⚠️ Contains standard Clarity analyzer warnings (non-critical)
✅ Ready for testing and deployment

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet
3. Integrate with data providers for real-world city metrics
4. Build frontend interface for city tracking and token management
