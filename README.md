# Monad Mini Demo 0 — DailyCheckIn

> Week 1 learning artifact: one verified Monad Testnet transaction, one AI-assisted Solidity contract draft, and one human code review.

## Project status

- **Real onchain action:** completed a 1 MON transfer on Monad Testnet.
- **Contract status:** written, reviewed, and compiled; **not yet deployed**.
- **Week 2 direction:** **Tech — application-layer smart contracts and dApps**.

## What I built

This Mini Demo 0 combines two Week 1 outputs:

1. A real Monad Testnet transfer, inspected through a block explorer.
2. A minimal `DailyCheckIn` Solidity contract generated with AI and then manually reviewed and corrected.

The goal is not to present a finished product. It is to show that I can connect a wallet, understand a transaction, read AI-generated code, find a product-logic mismatch, and document the decision clearly.

## Real onchain proof

| Field | Value |
|---|---|
| Network | Monad Testnet |
| Chain ID | `10143` |
| Transaction hash | `0x638f1e521811a0be0a884c38f618aaa55a1267be7482f142156c41636dafa23b` |
| Block | `44270360` |
| Status | `Success` |
| Value | `1 MON` |
| Gas | `21,000` |
| Transaction fee | `0.002182834643451 MON` |

[View the transaction on MonadVision](https://testnet.monadvision.com/tx/0x638f1e521811a0be0a884c38f618aaa55a1267be7482f142156c41636dafa23b)

![Monad Testnet transaction details](assets/transaction-details.png)

### What happened in this transaction?

The `from` address signed and submitted the transaction and paid the network fee. The `to` address received `1 MON`. The `value` field represents the native MON transferred and does not include gas. The transaction succeeded and was included in block `44270360`.

A failed transaction can still consume gas when the network has already validated and executed it, even if the intended state change is later reverted.

## AI-assisted Solidity contract

The contract lets each wallet check in once per UTC calendar day and tracks the wallet's total number of check-ins.

### AI draft

The AI draft used this rule:

```solidity
block.timestamp >= lastCheckInTime[msg.sender] + 1 days
```

This means “wait a full rolling 24 hours,” which was not the intended product rule.

### Human correction

I changed the logic to compare UTC day numbers:

```solidity
uint256 currentDay = block.timestamp / 1 days;
require(
    lastCheckInDay[msg.sender] != currentDay,
    "Already checked in today"
);
```

This implements “once per UTC calendar day.” For example, a user who checks in at 23:50 UTC can check in again after 00:00 UTC on the next day.

## Manual decisions and checks

1. **Requirement check:** fixed the difference between a rolling 24-hour cooldown and a UTC calendar-day rule.
2. **Permission check:** kept state updates tied to `msg.sender`, so a user cannot directly check in for another address.
3. **Complexity check:** did not add an owner, proxy, token reward, or external contract call because they are unnecessary for the minimum demo.
4. **Naming check:** changed `lastCheckInTime` to `lastCheckInDay` so the name matches the stored value.
5. **Security judgment:** accepted `block.timestamp` for a no-reward learning demo, but would reassess it before adding valuable rewards.

## AI contribution vs. human responsibility

### AI assisted with

- generating the first Solidity draft;
- explaining mappings, events, `msg.sender`, and view functions;
- suggesting a review and test checklist;
- structuring the Week 1 notes.

### I manually verified or decided

- whether the wallet and transaction data matched my actual activity;
- whether the code matched the product requirement;
- whether permissions were appropriate;
- whether extra owner, token, and upgrade logic was necessary;
- what should remain offchain and what should be recorded onchain;
- that no secret, private key, seed phrase, API key, or `.env` file was published.

## Repository structure

```text
.
├── README.md
├── index.html
├── styles.css
├── contracts/
│   ├── DailyCheckIn.sol
│   └── DailyCheckIn_AI_Draft.sol
├── assets/
│   ├── transaction-details.png
│   └── wallet-setup.png
└── docs/
    ├── WEEK1_BUILD_LOG.md
    └── AI_SOLIDITY_REVIEW.md
```

## Week 2 direction

**Tech — application-layer smart contracts and dApps.**

My next goal is to deploy `DailyCheckIn` to Monad Testnet, verify the contract, and build a minimal wallet-connected frontend that displays `canCheckIn`, transaction status, total check-ins, and a block-explorer link.

## Portfolio / resume line

> Built a Monad Testnet learning demo that documents a verified onchain transfer and an AI-assisted Solidity contract review, including a manual correction from a rolling 24-hour cooldown to a UTC calendar-day check-in rule.

## Security notice

This repository contains public testnet data only. It must not contain private keys, seed phrases, wallet passwords, API keys, access tokens, `.env` files, or real-asset authorization details.
