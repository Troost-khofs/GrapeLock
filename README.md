# GrapeLock

A blockchain-based NFT authentication system for fine wine vintages on the Stacks blockchain. GrapeLock issues collectible NFTs representing authenticated wine bottles with complete, immutable provenance tracking.

## Overview

GrapeLock provides a decentralized solution for wine authentication and provenance tracking. Each NFT represents a unique wine bottle with comprehensive metadata including vineyard information, vintage details, and a complete transfer history recorded immutably on-chain.

## Features

- **NFT Wine Authentication**: Mint NFTs representing authenticated fine wine bottles
- **Complete Metadata Storage**: Store comprehensive wine information including vineyard, vintage year, varietal, region, and bottle numbering
- **Immutable Provenance Tracking**: Automatic recording of all transfers and ownership changes
- **Authorized Authenticators**: Role-based access control for wine experts and certification bodies
- **SIP-009 Compliance**: Implements the standard Stacks NFT trait for interoperability
- **Transparency**: All authentication and transfer history publicly verifiable on-chain

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3.0
- **NFT Standard**: SIP-009 compatible
- **Token Type**: Non-fungible token (wine-nft)

## Project Structure

```
GrapeLock/
├── GrapeLock_contract/
│   ├── contracts/
│   │   └── GrapeLock.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml             # Development network configuration
│   │   ├── Testnet.toml            # Testnet configuration
│   │   └── Mainnet.toml            # Mainnet configuration
│   ├── Clarinet.toml               # Project configuration
│   └── package.json                # Node.js dependencies
└── README.md                       # This file
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet/testnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GrapeLock
```

2. Navigate to the contract directory:
```bash
cd GrapeLock_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests in the Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Minting a Wine NFT

Only authorized authenticators or the contract owner can mint wine NFTs:

```clarity
(contract-call? .GrapeLock mint-wine-nft
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
    "Chateau Margaux"                              ;; vineyard
    u2015                                          ;; vintage-year
    "Cabernet Sauvignon"                           ;; varietal
    "Bordeaux, France"                             ;; region
    u42                                            ;; bottle-number
    u1000                                          ;; total-bottles
)
```

### Transferring Wine NFT

```clarity
(contract-call? .GrapeLock transfer
    u1                                              ;; token-id
    tx-sender                                       ;; sender
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient
)
```

### Adding Provenance Notes

Token owners can add notes to document storage conditions, tastings, or other events:

```clarity
(contract-call? .GrapeLock add-provenance-note
    u1                                              ;; token-id
    "Stored in temperature-controlled cellar at 55F, 70% humidity"
)
```

### Querying Wine Information

```clarity
;; Get complete wine information
(contract-call? .GrapeLock get-wine-info u1)

;; Get wine metadata only
(contract-call? .GrapeLock get-wine-metadata u1)

;; Get provenance record
(contract-call? .GrapeLock get-provenance-record u1 u0)

;; Get total provenance records
(contract-call? .GrapeLock get-provenance-count u1)

;; Get current owner
(contract-call? .GrapeLock get-owner u1)
```

## Contract Functions

### Public Functions

#### mint-wine-nft
Mints a new wine NFT with complete metadata. Only callable by contract owner or authorized authenticators.

**Parameters:**
- `recipient` (principal): Address to receive the NFT
- `vineyard` (string-ascii 100): Name of the vineyard
- `vintage-year` (uint): Year of the vintage (must be > 1900)
- `varietal` (string-ascii 50): Grape varietal (e.g., "Cabernet Sauvignon")
- `region` (string-ascii 100): Wine region (e.g., "Bordeaux, France")
- `bottle-number` (uint): Individual bottle number
- `total-bottles` (uint): Total bottles in the production run

**Returns:** `(response uint uint)` - The new token ID on success

#### transfer
Transfers a wine NFT to a new owner and records the transfer in provenance history.

**Parameters:**
- `token-id` (uint): ID of the wine NFT
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)` - Success boolean on completion

#### add-authenticator
Adds an authorized authenticator who can mint wine NFTs. Only callable by contract owner.

**Parameters:**
- `authenticator` (principal): Address to authorize

**Returns:** `(response bool uint)` - Success boolean on completion

#### remove-authenticator
Removes an authorized authenticator. Only callable by contract owner.

**Parameters:**
- `authenticator` (principal): Address to deauthorize

**Returns:** `(response bool uint)` - Success boolean on completion

#### add-provenance-note
Adds a custom note to the provenance history. Only callable by token owner.

**Parameters:**
- `token-id` (uint): ID of the wine NFT
- `notes` (string-ascii 256): Provenance note to add

**Returns:** `(response bool uint)` - Success boolean on completion

### Read-Only Functions

#### get-wine-metadata
Returns the complete wine metadata for a given token.

**Parameters:**
- `token-id` (uint): ID of the wine NFT

**Returns:** Wine metadata object or none

#### get-wine-info
Returns comprehensive information including metadata, current owner, and provenance record count.

**Parameters:**
- `token-id` (uint): ID of the wine NFT

**Returns:** Complete wine information object

#### get-provenance-record
Returns a specific provenance record.

**Parameters:**
- `token-id` (uint): ID of the wine NFT
- `record-id` (uint): Provenance record index

**Returns:** Provenance record object or none

#### get-provenance-count
Returns the total number of provenance records for a token.

**Parameters:**
- `token-id` (uint): ID of the wine NFT

**Returns:** `(response uint uint)` - Number of provenance records

#### is-authorized-authenticator
Checks if an address is authorized to mint wine NFTs.

**Parameters:**
- `authenticator` (principal): Address to check

**Returns:** `(response bool uint)` - Authorization status

#### get-owner
Returns the current owner of a wine NFT.

**Parameters:**
- `token-id` (uint): ID of the wine NFT

**Returns:** `(response (optional principal) uint)` - Owner address or none

#### get-last-token-id
Returns the ID of the most recently minted token.

**Returns:** `(response uint uint)` - Last token ID

#### get-token-uri
Returns the token URI (currently returns none, can be implemented for metadata hosting).

**Parameters:**
- `token-id` (uint): ID of the wine NFT

**Returns:** `(response (optional string-utf8) uint)` - Token URI or none

## Data Structures

### Wine Metadata
```clarity
{
    vineyard: (string-ascii 100),      ;; Vineyard name
    vintage-year: uint,                ;; Year of vintage
    varietal: (string-ascii 50),       ;; Grape varietal
    region: (string-ascii 100),        ;; Geographic region
    bottle-number: uint,               ;; Individual bottle number
    total-bottles: uint,               ;; Total production size
    authentication-date: uint,         ;; Block height at authentication
    authenticator: principal           ;; Address of authenticator
}
```

### Provenance Record
```clarity
{
    from: principal,                   ;; Sender address
    to: principal,                     ;; Recipient address
    timestamp: uint,                   ;; Block height of transfer
    notes: (string-ascii 256)          ;; Transfer or event notes
}
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function can only be called by contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-exists | Token ID already exists |
| u103 | err-token-not-found | Token ID does not exist |
| u104 | err-unauthorized | Caller is not authorized (not an authenticator) |
| u105 | err-invalid-data | Input data validation failed |

## Deployment

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and test in the REPL:
```clarity
(contract-call? .GrapeLock mint-wine-nft ...)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Update the NFT trait implementation in `GrapeLock.clar`:
   - Uncomment the `use-trait` and `impl-trait` lines (lines 11-12)
   - Update the trait reference if using a different NFT trait contract

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Considerations

### Access Control
- **Contract Owner**: Has exclusive rights to add/remove authenticators
- **Authorized Authenticators**: Can mint new wine NFTs representing authenticated bottles
- **Token Owners**: Can transfer their NFTs and add provenance notes

### Data Validation
- Vintage year must be greater than 1900
- Bottle number cannot exceed total bottles produced
- Total bottles must be greater than zero
- Only token owners can initiate transfers

### Provenance Integrity
- All transfers are automatically recorded with timestamp
- Provenance records are immutable once created
- Complete ownership history is permanently preserved on-chain

### Best Practices
1. Carefully vet and authorize only trusted wine experts and certification bodies
2. Verify all wine metadata before minting NFTs
3. Use multi-signature wallets for contract owner operations in production
4. Regularly audit authorized authenticators list
5. Implement off-chain metadata storage (IPFS) for images and detailed information
6. Consider implementing URI functionality for richer metadata

## Roadmap

Future enhancements under consideration:

- Off-chain metadata integration (IPFS/Arweave)
- Fractional ownership support for rare vintages
- Marketplace integration
- Vintage certification document storage
- Tasting notes and reviews system
- Integration with physical authentication systems (NFC tags, QR codes)
- Multi-signature authentication for high-value bottles
- Insurance and valuation tracking

## Contributing

Contributions are welcome. Please ensure:
- Code follows Clarity best practices
- All functions are properly documented
- Security considerations are addressed
- Tests are included for new functionality

## License

This project is provided as-is for demonstration and educational purposes. Review and customize for your specific use case before production deployment.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Built with Clarity on the Stacks blockchain, leveraging Bitcoin's security for wine authentication and provenance tracking.
