# DesignChain Smart Contract

## Overview
DesignChain is a visual arts selection protocol with merit-based voting implemented on the Stacks blockchain using Clarity.

## Key Features

### 1. Artwork Submission
- Artists can submit artworks with title, description, and IPFS hash
- Each submission receives a unique artwork ID
- Voting period is set to 1008 blocks (~7 days)
- Artists earn reputation points (+5) for each submission

### 2. Merit-Based Voting System
- Users vote FOR or AGAINST artworks
- Voting power is calculated based on user reputation: `1 + (reputation_score / 10)`
- New users start with a base voting power of 1
- Each vote increases voter's reputation (+1)
- One vote per user per artwork
- Voting only allowed during active voting period

### 3. Reputation System
Users earn reputation through:
- Submitting artworks: +5 reputation
- Casting votes: +1 reputation
- Having successful artworks (more votes for than against): +10 reputation

Each user tracks:
- `reputation-score`: Total reputation points
- `artworks-submitted`: Number of artworks submitted
- `votes-cast`: Number of votes cast
- `successful-submissions`: Number of successful artworks

### 4. Artwork Finalization
- Anyone can finalize an artwork after voting period ends
- Artwork marked as inactive after finalization
- If votes-for > votes-against: artist receives +10 reputation and +1 successful submission
- Results include success status and vote counts

## Public Functions

### `submit-artwork`
```clarity
(submit-artwork (title (string-ascii 100)) (description (string-utf8 500)) (ipfs-hash (string-ascii 64)))
```
Submit a new artwork for community voting.

### `vote-on-artwork`
```clarity
(vote-on-artwork (artwork-id uint) (vote-for bool))
```
Vote on an artwork (true = for, false = against).

### `finalize-artwork`
```clarity
(finalize-artwork (artwork-id uint))
```
Finalize voting results after voting period ends.

## Read-Only Functions

- `get-artwork`: Get artwork details by ID
- `get-user-merit`: Get user's merit/reputation data
- `get-vote`: Check how a specific user voted on an artwork
- `get-total-artworks`: Get total number of submitted artworks
- `is-voting-active`: Check if voting is still active for an artwork
- `get-voting-power`: Calculate a user's current voting power
- `get-artwork-results`: Get current vote counts and status

## Data Structures

### Artworks Map
Stores artwork submissions with metadata and vote counts.

### User Merit Map
Tracks user reputation and participation statistics.

### Votes Map
Records individual votes with voting power and direction.

## Error Codes
- `u100`: ERR-NOT-AUTHORIZED
- `u101`: ERR-ARTWORK-NOT-FOUND
- `u102`: ERR-ALREADY-VOTED
- `u103`: ERR-VOTING-CLOSED
- `u104`: ERR-INVALID-VOTING-POWER
- `u105`: ERR-ARTWORK-ALREADY-EXISTS
- `u106`: ERR-INSUFFICIENT-VOTING-POWER

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 6 informational warnings about unchecked data (normal for public function parameters)

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet for testing
3. Consider adding features like:
   - Artwork categories
   - Curator roles
   - NFT minting for successful artworks
   - Prize pools or rewards
