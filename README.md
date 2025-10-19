# Carbon Timelock

A Clarity smart contract implementing time-locked carbon credits for long-term climate commitments on the Stacks blockchain. This contract enables organizations and individuals to demonstrate verifiable, long-term commitment to climate action by locking carbon credits for specified time periods.

## Overview

Carbon Timelock provides a transparent and immutable mechanism for locking carbon credits, ensuring that climate commitments cannot be reversed prematurely. By implementing time-based restrictions on carbon credit transfers, the contract creates accountability and demonstrates genuine long-term climate action.

## Features

- **Time-Locked Carbon Credits**: Lock carbon credits for specified block heights with minimum lock period enforcement
- **Fungible Token Standard**: Implements a fungible token (CARBON) representing carbon credits
- **Flexible Lock Periods**: Set custom unlock heights with minimum 1-day lock period (144 blocks)
- **Purpose Tracking**: Associate each timelock with a purpose description (up to 256 characters)
- **Multi-Timelock Support**: Users can create and manage multiple timelocks simultaneously
- **Ownership Verification**: Only token owners can unlock their timelocked credits
- **Transfer Functionality**: Transfer unlocked carbon credits to other users
- **Comprehensive Queries**: Read-only functions for transparency and verification
- **Immutable Records**: All timelock activities are permanently recorded on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Token Standard**: SIP-010 compatible fungible token
- **Token Name**: Carbon Credit
- **Token Symbol**: CARBON
- **Decimals**: 6
- **Minimum Lock Period**: 144 blocks (~24 hours with 10-minute block times)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI tool
- Node.js (v16 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd carbon-timelock
```

2. Navigate to the contract directory:
```bash
cd carbon-timelock_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet --version
```

## Usage Examples

### Minting Carbon Credits

Only the contract owner can mint new carbon credits:

```clarity
(contract-call? .carbon-timelock mint u1000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Locking Carbon Credits

Lock credits for a specified period with a purpose:

```clarity
(contract-call? .carbon-timelock lock-credits
    u500000
    u1000
    "Offset 2024 corporate emissions")
```

Parameters:
- `amount`: Number of carbon credits to lock (with 6 decimals)
- `unlock-height`: Block height when credits become unlockable
- `purpose`: Description of the lock purpose (max 256 characters)

### Unlocking Carbon Credits

Unlock credits after the timelock period expires:

```clarity
(contract-call? .carbon-timelock unlock-credits u0)
```

Parameters:
- `timelock-id`: The ID of the timelock to unlock

### Transferring Carbon Credits

Transfer unlocked credits to another address:

```clarity
(contract-call? .carbon-timelock transfer
    u100000
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    none)
```

### Querying Timelock Information

Check timelock details:

```clarity
(contract-call? .carbon-timelock get-timelock u0)
```

Get user's timelock count:

```clarity
(contract-call? .carbon-timelock get-user-timelock-count 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Check if timelock has expired:

```clarity
(contract-call? .carbon-timelock is-timelock-expired u0)
```

## Contract Functions Documentation

### Public Functions

#### `mint`
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mints new carbon credits. Only callable by contract owner.

**Parameters:**
- `amount`: Number of tokens to mint
- `recipient`: Principal to receive the minted tokens

**Returns:** `(response bool uint)`

**Errors:**
- `u100`: Not contract owner
- `u104`: Invalid amount (must be > 0)

---

#### `lock-credits`
```clarity
(define-public (lock-credits (amount uint) (unlock-height uint) (purpose (string-ascii 256))))
```
Locks carbon credits for a specified period.

**Parameters:**
- `amount`: Number of credits to lock
- `unlock-height`: Block height when credits become unlockable
- `purpose`: Description of lock purpose

**Returns:** `(response uint uint)` - Returns the timelock ID

**Errors:**
- `u104`: Invalid amount
- `u105`: Invalid unlock height (must be future block and meet minimum lock period)

---

#### `unlock-credits`
```clarity
(define-public (unlock-credits (timelock-id uint)))
```
Unlocks carbon credits after the timelock period expires.

**Parameters:**
- `timelock-id`: ID of the timelock to unlock

**Returns:** `(response uint uint)` - Returns the amount unlocked

**Errors:**
- `u101`: Not token owner
- `u103`: Timelock not expired
- `u106`: No timelock found
- `u107`: Already unlocked

---

#### `transfer`
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfers unlocked carbon credits to another user.

**Parameters:**
- `amount`: Number of credits to transfer
- `sender`: Source principal (must be tx-sender)
- `recipient`: Destination principal
- `memo`: Optional transfer memo

**Returns:** `(response bool uint)`

**Errors:**
- `u101`: Not token owner
- `u104`: Invalid amount
- `u102`: Insufficient balance

---

### Read-Only Functions

#### `get-timelock`
Returns details of a specific timelock including owner, amount, unlock height, locked-at block, unlock status, and purpose.

#### `get-user-timelock`
Returns the timelock ID for a user at a specific index.

#### `get-user-timelock-count`
Returns the total number of timelocks created by a user.

#### `get-balance`
Returns the carbon credit balance of an account.

#### `get-total-supply`
Returns the total supply of carbon credits.

#### `get-total-locked`
Returns the total amount of currently locked credits.

#### `get-contract-owner`
Returns the contract owner principal.

#### `get-name`
Returns the token name: "Carbon Credit".

#### `get-symbol`
Returns the token symbol: "CARBON".

#### `get-decimals`
Returns the number of decimals: 6.

#### `get-token-uri`
Returns the token metadata URI.

#### `is-timelock-expired`
Checks if a specific timelock has reached its unlock height.

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL:
```clarity
(contract-call? .carbon-timelock mint u1000000 tx-sender)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --deployment testnet
```

3. Verify deployment:
```bash
clarinet deployments check --deployment testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Ensure thorough testing on devnet and testnet

3. Deploy to mainnet:
```bash
clarinet deployments apply --deployment mainnet
```

4. Verify the contract on a Stacks explorer

## Testing

Run the test suite:

```bash
clarinet test
```

Run with coverage:

```bash
clarinet test --coverage
```

## Security Notes

### Access Control
- Only the contract owner can mint new carbon credits
- Only timelock owners can unlock their own credits
- Transfer function validates sender ownership

### Timelock Guarantees
- Minimum lock period of 144 blocks (~24 hours) is enforced
- Unlock height must be in the future when creating a timelock
- Credits cannot be unlocked before the specified block height
- Timelocks cannot be unlocked twice

### Token Safety
- Credits are held by the contract (as-contract) during the lock period
- Proper balance checks prevent over-transfers
- Amount validation ensures positive values only

### Considerations
- Once credits are locked, they cannot be unlocked early under any circumstances
- Contract owner has minting privileges - consider multi-sig for production
- No emergency unlock mechanism exists by design to ensure commitment integrity
- Users should verify unlock heights before creating timelocks
- Block times on Stacks average 10 minutes but can vary

### Best Practices
- Always verify timelock details before locking significant amounts
- Calculate unlock heights with buffer time to account for block time variance
- Keep track of timelock IDs for future unlocking
- Monitor total locked amounts and individual timelock statuses
- Consider implementing multi-signature control for contract owner operations in production

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires contract owner privileges |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-timelock-not-expired | Timelock period has not expired yet |
| u104 | err-invalid-amount | Amount must be greater than zero |
| u105 | err-invalid-unlock-height | Unlock height is invalid or doesn't meet minimum lock period |
| u106 | err-no-timelock-found | Timelock ID does not exist |
| u107 | err-already-unlocked | Timelock has already been unlocked |

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## License

See LICENSE file for details.

## Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/overview)
