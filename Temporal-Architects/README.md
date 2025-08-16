# Temporal Powers Marketplace Smart Contract

A decentralized marketplace built on the Stacks blockchain for trading temporal manipulation abilities. This smart contract enables users to buy, sell, and trade various time-based powers with built-in escrow protection, dispute resolution, and reputation management.

## Overview

The Temporal Powers Marketplace allows users to create listings for temporal abilities, purchase powers from other users, and manage transactions through a secure escrow system. All transactions are protected by a 7-day escrow period and comprehensive dispute resolution mechanism.

## Features

- **Decentralized Trading**: Buy and sell temporal abilities without intermediaries
- **Escrow Protection**: 7-day escrow period for all transactions
- **Dispute Resolution**: Administrative dispute handling with multiple resolution options
- **Reputation System**: User ratings and transaction history tracking
- **Platform Fees**: 2% platform fee on all successful transactions
- **Account Management**: Deposit and withdraw STX tokens
- **Multiple Ability Types**: Support for four different temporal manipulation powers

## Temporal Ability Types

The marketplace supports four distinct types of temporal powers:

1. **Temporal Deceleration** (Type 1): Slow down time
2. **Temporal Acceleration** (Type 2): Speed up time
3. **Temporal Stasis** (Type 3): Freeze time completely
4. **Temporal Reversal** (Type 4): Rewind time

## Core Functions

### Marketplace Operations

#### Create Listing
```clarity
(create-temporal-ability-listing ability-type effect-duration asking-price item-description)
```
Creates a new marketplace listing for a temporal ability.

**Parameters:**
- `ability-type`: Type of temporal ability (1-4)
- `effect-duration`: Duration of the ability effect in seconds
- `asking-price`: Price in microSTX
- `item-description`: Description of the ability (max 256 characters)

#### Purchase Ability
```clarity
(purchase-temporal-ability listing-identifier)
```
Purchases a temporal ability and places funds in escrow.

**Parameters:**
- `listing-identifier`: Unique ID of the listing to purchase

#### Activate Power
```clarity
(activate-temporal-power ability-identifier)
```
Activates a purchased temporal ability (can only be used once).

**Parameters:**
- `ability-identifier`: ID of the purchased ability

#### Cancel Listing
```clarity
(cancel-marketplace-listing listing-identifier)
```
Cancels an active listing (seller only).

### Escrow Management

#### Release Escrow
```clarity
(release-escrowed-payment buyer-address ability-identifier)
```
Releases escrowed funds to the seller. Can be called by the buyer manually or automatically after 7 days.

### Financial Operations

#### Deposit Funds
```clarity
(deposit-funds-to-account deposit-amount)
```
Deposits STX tokens to user's marketplace account.

#### Withdraw Funds
```clarity
(withdraw-funds-from-account withdrawal-amount)
```
Withdraws STX tokens from user's marketplace account.

### Dispute System

#### Create Dispute
```clarity
(initiate-marketplace-dispute ability-identifier dispute-reasoning)
```
Creates a dispute for a problematic transaction (must be within escrow period).

#### Resolve Dispute
```clarity
(resolve-marketplace-dispute dispute-identifier resolution-decision admin-notes)
```
Administrative function to resolve disputes with three possible outcomes:
- Favor buyer (full refund)
- Favor seller (full payment)
- Split payment (50/50)

## Query Functions

### Marketplace Data
- `retrieve-listing-details(listing-id)`: Get listing information
- `get-marketplace-statistics()`: Get overall marketplace stats
- `get-user-current-balance(user-address)`: Check user's account balance

### User Information
- `get-user-reputation-data(user-address)`: Get user's reputation scores
- `calculate-user-reputation-score(user-address)`: Calculate overall reputation
- `retrieve-purchased-ability(buyer-address, ability-id)`: Get purchased ability details

### Escrow and Disputes
- `get-escrow-details(buyer-address, ability-id)`: Get escrow information
- `retrieve-dispute-information(dispute-id)`: Get dispute details

## Error Codes

The contract uses standardized error codes for different failure scenarios:

- `u100`: Unauthorized access
- `u101`: Resource already exists
- `u102`: Resource not found
- `u103`: Insufficient balance
- `u104`: Invalid amount specified
- `u105`: Item already sold
- `u106`: Cannot purchase own listing
- `u107`: Invalid time duration
- `u108`: Invalid price amount
- `u109`: Review already exists
- `u110`: Cannot review own item
- `u111`: Invalid rating value
- `u112`: Dispute already created
- `u113`: Dispute not found
- `u114`: Dispute already resolved
- `u115`: Escrow time expired
- `u116`: Escrow still active

## Configuration

### Constants
- **Platform Fee**: 2% (200 basis points)
- **Escrow Duration**: 7 days (604,800 seconds)
- **Contract Administrator**: Set to deployment address

### Data Storage

The contract maintains several maps for different data types:
- `temporal-ability-listings`: Active and completed listings
- `user-account-balances`: User STX balances
- `acquired-temporal-powers`: Purchased abilities
- `user-reputation-scores`: User reputation data
- `marketplace-reviews`: User reviews and ratings
- `held-escrow-funds`: Escrowed transaction funds
- `marketplace-disputes`: Dispute records

## Security Features

1. **Access Control**: Functions restricted to appropriate users (buyers, sellers, admin)
2. **Input Validation**: All parameters validated for correct types and ranges
3. **Escrow Protection**: Funds held in contract until release conditions met
4. **Anti-Self-Trading**: Users cannot purchase their own listings
5. **Time-Based Validation**: Abilities expire and escrow has time limits
6. **Dispute Resolution**: Administrative oversight for problematic transactions

## Deployment

1. Deploy the contract to Stacks blockchain
2. Call `initialize-marketplace-contract()` as the contract administrator
3. Users can begin creating listings and trading temporal abilities

## Usage Example

```clarity
;; Create a temporal stasis listing
(contract-call? .temporal-marketplace create-temporal-ability-listing u3 u3600 u1000000 "One-hour time freeze ability")

;; Purchase the listing
(contract-call? .temporal-marketplace purchase-temporal-ability u1)

;; Activate the purchased ability
(contract-call? .temporal-marketplace activate-temporal-power u1)

;; Release escrow payment
(contract-call? .temporal-marketplace release-escrowed-payment tx-sender u1)
```