# Tradehaven

**Tradehaven** is a blockchain-based card trading game contract built on Clarity. It enables players to mint, trade, and swap digital collectible cards as non-fungible tokens (NFTs). The contract provides a decentralized environment for in-game asset ownership, secure peer-to-peer exchanges, and marketplace transactions without intermediaries.

---

## Overview

Players in Tradehaven can collect unique game cards, each defined by attributes such as attack, defense, tier, and category. Cards are tokenized as NFTs, granting players full ownership and tradability within the ecosystem. The contract supports admin card minting, marketplace sales, and player-to-player swaps, forming a self-sustaining trading economy.

---

## Core Features

* NFT Card Creation: Mint unique cards with on-chain attributes.
* On-Chain Marketplace: List cards for sale, cancel listings, or purchase directly using STX.
* Direct Swaps: Two players can exchange cards securely on-chain.
* Ownership Verification: Only legitimate card owners can sell or trade.
* Immutable Attributes: Card properties are permanently stored and verifiable.

---

## Data Structures

| Data Map           | Key    | Description                                                    |
| ------------------ | ------ | -------------------------------------------------------------- |
| `card-attributes`  | `uint` | Stores each card’s title, attack, defense, tier, and category. |
| `card-marketplace` | `uint` | Tracks marketplace listings with price and seller information. |

### Variables

* `card-counter`: Tracks the total number of minted cards.
* `game-manager`: The contract deployer authorized to mint cards.

---

## Contract Functions

### Admin Function

#### `mint-card (title attack defense tier category)`

Creates a new card with specified attributes. Restricted to the game manager.
**Returns:** Unique `card-id`.
**Errors:** `err-manager-only` if the caller is not the admin.

---

### Marketplace Functions

#### `sell-card (card-id price)`

Lists a card for sale and transfers custody to the contract until sold or canceled.
**Errors:**

* `err-not-card-owner` if caller doesn’t own the card.
* `err-invalid-card` if the card does not exist.

#### `cancel-sale (card-id)`

Cancels a listing and returns the card to the owner.
**Errors:**

* `err-invalid-card` if the card isn’t listed.
* `err-not-card-owner` if the caller isn’t the original seller.

#### `purchase-card (card-id)`

Allows a player to buy a listed card by transferring STX to the seller.
**Errors:**

* `err-invalid-card` if the card isn’t listed.
* `err-insufficient-balance` if payment fails.

---

### Player-to-Player Trading

#### `swap-cards (send-card-id receive-card-id recipient)`

Executes a direct exchange of cards between two players.
**Errors:**

* `err-not-card-owner` if a player doesn’t own their respective card.
* `err-invalid-card` if a referenced card doesn’t exist.

---

## Read-Only Functions

| Function                            | Description                                        |
| ----------------------------------- | -------------------------------------------------- |
| `get-card-attributes (card-id)`     | Returns a card’s attributes and metadata.          |
| `get-marketplace-listing (card-id)` | Retrieves listing information for a specific card. |
| `get-card-owner (card-id)`          | Returns the current card owner.                    |

---

## Error Codes

| Code   | Error                      | Description                                   |
| ------ | -------------------------- | --------------------------------------------- |
| `u100` | `err-manager-only`         | Restricted to the game manager.               |
| `u101` | `err-not-card-owner`       | Caller does not own the specified card.       |
| `u102` | `err-invalid-card`         | The specified card does not exist.            |
| `u103` | `err-card-exists`          | Duplicate card creation attempt.              |
| `u104` | `err-insufficient-balance` | Insufficient STX to complete the transaction. |

---

## Security and Logic Notes

* Cards cannot be duplicated or modified after minting.
* Marketplace transactions are atomic, ensuring no partial transfers.
* Ownership checks prevent unauthorized sales or trades.
* Escrow mechanism holds cards safely during marketplace listing.

---

## Example Flow

1. Admin mints new cards using `mint-card`.
2. Player A lists a card for sale using `sell-card`.
3. Player B purchases it using `purchase-card`.
4. Alternatively, Player A and Player B can trade directly with `swap-cards`.

---

## Summary

Tradehaven provides a decentralized framework for trading and managing NFT-based game cards. It promotes fair trading, player ownership, and a transparent economy entirely governed by smart contract logic.
