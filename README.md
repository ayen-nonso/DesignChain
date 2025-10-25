# DesignChain

A decentralized visual arts selection protocol with merit-based voting built on the Stacks blockchain using Clarity smart contracts.

## Description

DesignChain is a transparent and fair platform for submitting, voting on, and selecting visual artworks through a merit-based voting system. Users earn reputation through active participation, which increases their voting power over time. Artists submit their work with IPFS-hosted images, and the community votes to determine which pieces are selected.

## Features

- **Decentralized Artwork Submission**: Artists can submit visual artworks with metadata stored on-chain and images hosted on IPFS
- **Merit-Based Voting System**: Users earn reputation points through participation, which translates to increased voting power
- **Time-Bound Voting Periods**: Each artwork has a 7-day voting window (approximately 1,008 blocks)
- **Transparent Vote Counting**: All votes are recorded on-chain with weighted voting power
- **Reputation Rewards**: Artists earn reputation bonuses for successful submissions
- **One Vote Per User**: Prevents vote manipulation by limiting each user to one vote per artwork
- **Automatic Finalization**: Anyone can finalize voting after the period ends
- **Public Verification**: All artwork details, votes, and user merit scores are publicly queryable

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v3
- **Voting Period**: 1,008 blocks (approximately 7 days)
- **Base Voting Power**: 1 vote (increases with reputation)
- **Reputation Calculation**: Base power + (reputation score / 10)

### Data Structures

**Artworks**
- Artwork ID (unique identifier)
- Artist (principal address)
- Title (up to 100 ASCII characters)
- Description (up to 500 UTF-8 characters)
- IPFS Hash (64 ASCII characters)
- Vote counts (for and against)
- Submission block height
- Voting end block height
- Active status

**User Merit**
- Reputation score
- Artworks submitted count
- Votes cast count
- Successful submissions count

**Votes**
- Artwork ID and voter mapping
- Vote power (weighted by reputation)
- Vote type (for or against)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- Node.js and npm (optional, for additional tooling)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DesignChain
```

2. Navigate to the contract directory:
```bash
cd DesignChain_contract
```

3. Install dependencies (if using npm tooling):
```bash
npm install
```

4. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Submit an Artwork

```clarity
(contract-call? .DesignChain submit-artwork
    "Sunset Over Mountains"
    u"A beautiful landscape painting capturing the golden hour"
    "QmXxxx...xxxxx")
```

**Returns**: `(ok u0)` where u0 is the artwork ID

### Vote on an Artwork

```clarity
;; Vote in favor
(contract-call? .DesignChain vote-on-artwork u0 true)

;; Vote against
(contract-call? .DesignChain vote-on-artwork u0 false)
```

**Returns**: `(ok true)` on success

### Finalize Artwork Voting

```clarity
(contract-call? .DesignChain finalize-artwork u0)
```

**Returns**: `(ok { success: true, votes-for: u15, votes-against: u3 })`

### Query Artwork Details

```clarity
(contract-call? .DesignChain get-artwork u0)
```

### Check User Merit

```clarity
(contract-call? .DesignChain get-user-merit 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Get Voting Power

```clarity
(contract-call? .DesignChain get-voting-power 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Check Artwork Results

```clarity
(contract-call? .DesignChain get-artwork-results u0)
```

## Contract Functions Documentation

### Public Functions

#### `submit-artwork`
Submits a new artwork for community voting.

**Parameters:**
- `title` (string-ascii 100): Artwork title
- `description` (string-utf8 500): Artwork description
- `ipfs-hash` (string-ascii 64): IPFS content identifier

**Returns:** `(ok uint)` - The artwork ID

**Effects:**
- Creates new artwork entry
- Initializes user merit if first submission
- Awards +5 reputation to submitter
- Increments total artwork counter

#### `vote-on-artwork`
Casts a vote on an artwork during the voting period.

**Parameters:**
- `artwork-id` (uint): ID of the artwork
- `vote-for` (bool): true for approval, false for rejection

**Returns:** `(ok true)` on success

**Validations:**
- Voting period must be active
- User must not have already voted
- Artwork must exist and be active

**Effects:**
- Records vote with weighted power
- Updates artwork vote tallies
- Awards +1 reputation to voter

#### `finalize-artwork`
Finalizes the voting results after the voting period ends.

**Parameters:**
- `artwork-id` (uint): ID of the artwork to finalize

**Returns:** `(ok { success: bool, votes-for: uint, votes-against: uint })`

**Validations:**
- Voting period must have ended
- Artwork must still be active (not finalized)

**Effects:**
- Marks artwork as finalized (is-active = false)
- Awards +10 reputation to artist if votes-for > votes-against
- Increments successful submissions counter for winning artists

### Read-Only Functions

#### `get-artwork`
Retrieves complete artwork information.

**Parameters:**
- `artwork-id` (uint): Artwork identifier

**Returns:** `(ok (optional artwork-data))`

#### `get-user-merit`
Retrieves user reputation and statistics.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok (optional merit-data))`

#### `get-vote`
Retrieves a specific user's vote on an artwork.

**Parameters:**
- `artwork-id` (uint): Artwork identifier
- `voter` (principal): Voter's principal address

**Returns:** `(ok (optional vote-data))`

#### `get-total-artworks`
Returns the total number of artworks submitted.

**Returns:** `(ok uint)`

#### `is-voting-active`
Checks if voting is currently active for an artwork.

**Parameters:**
- `artwork-id` (uint): Artwork identifier

**Returns:** `(ok bool)`

#### `get-voting-power`
Calculates a user's current voting power.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok uint)`

#### `get-artwork-results`
Retrieves voting results for an artwork.

**Parameters:**
- `artwork-id` (uint): Artwork identifier

**Returns:** `(ok { votes-for: uint, votes-against: uint, is-active: bool, voting-ended: bool })`

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .DesignChain submit-artwork "Test Art" u"Test Description" "QmTest123")
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production configuration

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify the contract on a Stacks explorer

## Error Codes

- `u100` - ERR-NOT-AUTHORIZED: Unauthorized action
- `u101` - ERR-ARTWORK-NOT-FOUND: Artwork ID does not exist
- `u102` - ERR-ALREADY-VOTED: User has already voted on this artwork
- `u103` - ERR-VOTING-CLOSED: Voting period has ended or not started
- `u104` - ERR-INVALID-VOTING-POWER: Invalid voting power calculation
- `u105` - ERR-ARTWORK-ALREADY-EXISTS: Artwork with this ID already exists
- `u106` - ERR-INSUFFICIENT-VOTING-POWER: User lacks required voting power

## Security Notes

### Auditing Recommendations

- This contract has not undergone a formal security audit
- Conduct thorough testing before mainnet deployment
- Consider engaging professional auditors for production use

### Known Considerations

1. **Merit System**: Initial reputation score is set to 1 for all new users, providing equal starting voting power
2. **Voting Power Calculation**: Based on reputation/10, preventing excessive power concentration
3. **No Vote Retraction**: Votes are final once cast; users cannot change their votes
4. **IPFS Dependency**: Artwork images rely on IPFS availability; consider pinning important content
5. **Block Height Timing**: Voting periods calculated in blocks may vary slightly in real-world time
6. **Finalization**: Anyone can finalize voting after the period ends, ensuring no artwork remains in limbo
7. **Reputation Rewards**: Fixed reputation awards (5 for submission, 1 for voting, 10 for success) could be adjusted based on community needs

### Best Practices for Users

- Store IPFS hashes securely and ensure content is pinned
- Verify artwork details before voting
- Monitor voting periods using block heights
- Regularly check user merit scores to track reputation growth

## Development

### Project Structure

```
DesignChain/
├── DesignChain_contract/
│   ├── contracts/
│   │   └── DesignChain.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml
│   └── package.json
└── README.md
```

### Testing

Run contract checks:
```bash
clarinet check
```

Run unit tests (if available):
```bash
clarinet test
```

### Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

Please refer to the LICENSE file in the repository for licensing information.

## Contact and Support

For questions, issues, or contributions, please open an issue on the project repository.

---

Built with Clarity on Stacks blockchain.
