# CommodityTrade

A multi-signature wallet smart contract for commodity trading built on the Stacks blockchain. This contract implements a three-party approval system requiring authorization from a trader, risk manager, and settlement agent before executing transactions.

## Overview

CommodityTrade provides a secure framework for managing commodity trading transactions through a multi-signature approval mechanism. The contract ensures that all transactions undergo proper scrutiny by requiring consensus from three distinct roles, reducing risk and ensuring compliance with trading protocols.

## Features

- **Multi-Signature Authorization**: Requires approval from three distinct roles (trader, risk manager, settlement agent) before executing transactions
- **Role-Based Access Control**: Granular permission management for different participants in the trading workflow
- **Transaction Lifecycle Management**: Complete transaction workflow from proposal to execution or cancellation
- **Automatic Approval**: Transaction proposers automatically approve for their role
- **Balance Management**: Built-in STX deposit and balance checking functionality
- **Transaction Tracking**: Comprehensive transaction history with status tracking and metadata
- **Security Controls**: Owner-only administrative functions and validation checks
- **Transparent Approval Status**: Query approval status for any transaction and role combination

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Epoch**: Latest
- **Token**: STX (Stacks native token)

### Contract Architecture

#### Constants

**Error Codes**:
- `err-owner-only` (u100): Action restricted to contract owner
- `err-not-authorized` (u101): Caller lacks required role
- `err-transaction-not-found` (u102): Transaction ID does not exist
- `err-already-approved` (u103): Role has already approved this transaction
- `err-already-executed` (u104): Transaction has already been executed or cancelled
- `err-insufficient-approvals` (u105): Not all required approvals are present
- `err-invalid-role` (u106): Invalid role specified
- `err-role-already-assigned` (u107): Address already has this role
- `err-insufficient-balance` (u108): Contract lacks sufficient STX balance

**Transaction Status**:
- `status-pending` (u0): Transaction awaiting approvals
- `status-executed` (u1): Transaction successfully executed
- `status-cancelled` (u2): Transaction cancelled by owner

**Roles**:
- `role-trader` (u1): Initiates and manages trades
- `role-risk-manager` (u2): Assesses and approves trading risks
- `role-settlement-agent` (u3): Handles final settlement and execution

#### Data Structures

**Transaction Record**:
```clarity
{
    recipient: principal,
    amount: uint,
    memo: (string-ascii 100),
    status: uint,
    created-by: principal,
    created-at: uint
}
```

**Approval Record**:
```clarity
{
    transaction-id: uint,
    role: uint
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for contract interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CommodityTrade
```

2. Navigate to the contract directory:
```bash
cd CommodityTrade_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initializing Roles

The contract owner must first authorize addresses for each role:

```clarity
;; Add a trader
(contract-call? .CommodityTrade add-trader 'ST1TRADER_ADDRESS)

;; Add a risk manager
(contract-call? .CommodityTrade add-risk-manager 'ST1RISK_MANAGER_ADDRESS)

;; Add a settlement agent
(contract-call? .CommodityTrade add-settlement-agent 'ST1SETTLEMENT_AGENT_ADDRESS)
```

### Depositing Funds

Any user can deposit STX into the contract:

```clarity
;; Deposit 1000 microSTX
(contract-call? .CommodityTrade deposit u1000000)
```

### Creating a Transaction

Any authorized role can propose a transaction:

```clarity
;; Propose a transaction to send 500 microSTX
(contract-call? .CommodityTrade propose-transaction
    'ST1RECIPIENT_ADDRESS
    u500000
    "Commodity purchase - Batch #123")
```

This returns a transaction ID and automatically records approval from the proposer's role.

### Approving a Transaction

Each of the other two roles must approve:

```clarity
;; Risk manager approves transaction 0
(contract-call? .CommodityTrade approve-transaction u0)

;; Settlement agent approves transaction 0
(contract-call? .CommodityTrade approve-transaction u0)
```

### Executing a Transaction

Once all three approvals are obtained, anyone can execute the transaction:

```clarity
;; Execute transaction 0
(contract-call? .CommodityTrade execute-transaction u0)
```

### Checking Transaction Status

Query transaction details and approval status:

```clarity
;; Get transaction details
(contract-call? .CommodityTrade get-transaction u0)

;; Check if all approvals are present
(contract-call? .CommodityTrade check-all-approvals u0)

;; Check specific role approval
(contract-call? .CommodityTrade get-approval u0 u1) ;; Check trader approval
```

### Checking Balances and Roles

```clarity
;; Get contract balance
(contract-call? .CommodityTrade get-balance)

;; Check if address is a trader
(contract-call? .CommodityTrade is-trader 'ST1TRADER_ADDRESS)

;; Check if address is a risk manager
(contract-call? .CommodityTrade is-risk-manager 'ST1RISK_MANAGER_ADDRESS)

;; Check if address is a settlement agent
(contract-call? .CommodityTrade is-settlement-agent 'ST1SETTLEMENT_AGENT_ADDRESS)
```

## Contract Functions Documentation

### Administrative Functions (Owner Only)

#### `add-trader`
```clarity
(define-public (add-trader (trader principal)) (response bool uint))
```
Authorizes an address as a trader.
- **Parameters**: `trader` - Principal address to authorize
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-role-already-assigned`

#### `add-risk-manager`
```clarity
(define-public (add-risk-manager (risk-manager principal)) (response bool uint))
```
Authorizes an address as a risk manager.
- **Parameters**: `risk-manager` - Principal address to authorize
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-role-already-assigned`

#### `add-settlement-agent`
```clarity
(define-public (add-settlement-agent (settlement-agent principal)) (response bool uint))
```
Authorizes an address as a settlement agent.
- **Parameters**: `settlement-agent` - Principal address to authorize
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-role-already-assigned`

#### `remove-trader`
```clarity
(define-public (remove-trader (trader principal)) (response bool uint))
```
Removes trader authorization from an address.
- **Parameters**: `trader` - Principal address to revoke
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `remove-risk-manager`
```clarity
(define-public (remove-risk-manager (risk-manager principal)) (response bool uint))
```
Removes risk manager authorization from an address.
- **Parameters**: `risk-manager` - Principal address to revoke
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `remove-settlement-agent`
```clarity
(define-public (remove-settlement-agent (settlement-agent principal)) (response bool uint))
```
Removes settlement agent authorization from an address.
- **Parameters**: `settlement-agent` - Principal address to revoke
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`

#### `cancel-transaction`
```clarity
(define-public (cancel-transaction (transaction-id uint)) (response bool uint))
```
Cancels a pending transaction.
- **Parameters**: `transaction-id` - ID of transaction to cancel
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`, `err-transaction-not-found`, `err-already-executed`

### Transaction Functions

#### `propose-transaction`
```clarity
(define-public (propose-transaction (recipient principal) (amount uint) (memo (string-ascii 100))) (response uint uint))
```
Creates a new transaction proposal. Caller must have an authorized role.
- **Parameters**:
  - `recipient` - Principal address to receive funds
  - `amount` - Amount in microSTX to transfer
  - `memo` - Description of transaction (max 100 ASCII characters)
- **Returns**: Transaction ID on success
- **Errors**: `err-not-authorized`
- **Note**: Automatically records approval from proposer's role

#### `approve-transaction`
```clarity
(define-public (approve-transaction (transaction-id uint)) (response bool uint))
```
Approves a pending transaction with caller's role.
- **Parameters**: `transaction-id` - ID of transaction to approve
- **Returns**: `(ok true)` on success
- **Errors**: `err-transaction-not-found`, `err-not-authorized`, `err-already-executed`, `err-already-approved`

#### `execute-transaction`
```clarity
(define-public (execute-transaction (transaction-id uint)) (response bool uint))
```
Executes a transaction that has all required approvals.
- **Parameters**: `transaction-id` - ID of transaction to execute
- **Returns**: `(ok true)` on success
- **Errors**: `err-transaction-not-found`, `err-already-executed`, `err-insufficient-approvals`, `err-insufficient-balance`

#### `deposit`
```clarity
(define-public (deposit (amount uint)) (response bool uint))
```
Deposits STX into the contract.
- **Parameters**: `amount` - Amount in microSTX to deposit
- **Returns**: `(ok true)` on success

### Read-Only Functions

#### `get-transaction`
```clarity
(define-read-only (get-transaction (transaction-id uint)) (optional {...}))
```
Retrieves transaction details.
- **Parameters**: `transaction-id` - ID of transaction to query
- **Returns**: Optional transaction record

#### `get-approval`
```clarity
(define-read-only (get-approval (transaction-id uint) (role uint)) (optional principal))
```
Gets the approver for a specific role on a transaction.
- **Parameters**:
  - `transaction-id` - ID of transaction
  - `role` - Role ID (u1=trader, u2=risk-manager, u3=settlement-agent)
- **Returns**: Optional principal address of approver

#### `is-trader`
```clarity
(define-read-only (is-trader (address principal)) bool)
```
Checks if an address is an authorized trader.

#### `is-risk-manager`
```clarity
(define-read-only (is-risk-manager (address principal)) bool)
```
Checks if an address is an authorized risk manager.

#### `is-settlement-agent`
```clarity
(define-read-only (is-settlement-agent (address principal)) bool)
```
Checks if an address is an authorized settlement agent.

#### `get-transaction-nonce`
```clarity
(define-read-only (get-transaction-nonce) uint)
```
Returns the current transaction nonce (next transaction ID).

#### `check-all-approvals`
```clarity
(define-read-only (check-all-approvals (transaction-id uint)) bool)
```
Checks if a transaction has all three required approvals.

#### `get-balance`
```clarity
(define-read-only (get-balance) uint)
```
Returns the contract's STX balance in microSTX.

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL:
```clarity
::deploy
(contract-call? .CommodityTrade add-trader tx-sender)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Note the deployed contract address for interaction

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify the contract deployment on a Stacks explorer

### Post-Deployment Steps

1. **Initialize Roles**: Immediately add authorized addresses for all three roles
```clarity
(contract-call? <contract-address>.CommodityTrade add-trader 'ST1TRADER)
(contract-call? <contract-address>.CommodityTrade add-risk-manager 'ST1RISK_MGR)
(contract-call? <contract-address>.CommodityTrade add-settlement-agent 'ST1SETTLEMENT)
```

2. **Fund the Contract**: Deposit initial STX balance
```clarity
(contract-call? <contract-address>.CommodityTrade deposit u10000000)
```

3. **Test Transaction Flow**: Create and execute a test transaction with minimal amount

4. **Document Addresses**: Keep secure records of:
   - Contract address
   - Owner address
   - All authorized role addresses

## Security Notes

### Access Control

- **Owner Privileges**: The contract owner (deployer) has exclusive control over:
  - Adding/removing traders
  - Adding/removing risk managers
  - Adding/removing settlement agents
  - Cancelling transactions

- **Role Assignment**: Ensure the owner's private key is secured using hardware wallet or multi-sig solution

- **Role Verification**: Always verify role assignments after deployment using read-only functions

### Transaction Security

- **Three-Party Approval**: All transactions require consensus from three independent roles, preventing unilateral action

- **No Double Approval**: A single role cannot approve the same transaction twice

- **Automatic Creator Approval**: Transaction proposers automatically approve with their role, requiring only two additional approvals

- **Status Checks**: Transactions can only be executed when in pending status with all approvals

### Best Practices

1. **Role Separation**: Never assign multiple roles to the same address. Each role should be controlled by independent parties.

2. **Regular Audits**: Periodically review authorized addresses and remove inactive or compromised accounts.

3. **Transaction Monitoring**: Monitor all proposed transactions before approving. Verify:
   - Recipient address is correct
   - Amount is accurate
   - Memo matches the intended transaction
   - Contract has sufficient balance

4. **Balance Management**: Maintain appropriate contract balance. Avoid over-funding to minimize risk exposure.

5. **Memo Usage**: Use descriptive memos for all transactions to maintain clear audit trails.

6. **Cancellation Policy**: Establish clear guidelines for when the owner should cancel transactions.

7. **Key Management**:
   - Use hardware wallets for all role addresses
   - Implement secure key backup procedures
   - Consider multi-signature wallets for the owner address

8. **Testing**: Thoroughly test on devnet and testnet before mainnet deployment.

9. **Emergency Procedures**: Establish protocols for:
   - Compromised role addresses
   - Disputed transactions
   - Contract migration if necessary

### Known Limitations

- **No Time Locks**: Transactions have no expiration time. Consider implementing external monitoring for stale transactions.

- **No Transaction Modification**: Once proposed, transaction details cannot be modified. Cancellation and re-proposal is required.

- **Single Contract Balance**: All transactions draw from the same contract balance. Consider implementing sub-accounts if needed.

- **No Withdrawal Limits**: The contract does not enforce per-transaction or daily limits. Implement external monitoring if required.

### Auditing Recommendations

Before production use:

1. Conduct formal security audit by qualified Clarity auditors
2. Perform extensive testing of all transaction scenarios
3. Test emergency cancellation procedures
4. Verify role authorization and revocation functions
5. Test with maximum and minimum STX amounts
6. Validate error handling for all edge cases
7. Review gas costs for all operations

## License

This project is provided as-is for educational and commercial use. Please ensure proper auditing before deploying to mainnet with real funds.

## Support

For issues, questions, or contributions, please refer to the project repository.

## Version History

- **v1.0.0**: Initial release with core multi-signature functionality
  - Three-role approval system
  - Transaction lifecycle management
  - Role-based access control
  - STX deposit and transfer capabilities
