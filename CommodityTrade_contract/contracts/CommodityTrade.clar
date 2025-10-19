;; title: CommodityTrade
;; version: 1.0.0
;; summary: Multi-signature wallet for commodity trading
;; description: A multi-signature wallet requiring approval from trader, risk manager,
;;              and settlement agent for commodity trade transactions

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-transaction-not-found (err u102))
(define-constant err-already-approved (err u103))
(define-constant err-already-executed (err u104))
(define-constant err-insufficient-approvals (err u105))
(define-constant err-invalid-role (err u106))
(define-constant err-role-already-assigned (err u107))
(define-constant err-insufficient-balance (err u108))

;; Transaction status constants
(define-constant status-pending u0)
(define-constant status-executed u1)
(define-constant status-cancelled u2)

;; Role constants
(define-constant role-trader u1)
(define-constant role-risk-manager u2)
(define-constant role-settlement-agent u3)

;; data vars
(define-data-var transaction-nonce uint u0)

;; data maps

;; Map to store authorized addresses for each role
(define-map authorized-traders principal bool)
(define-map authorized-risk-managers principal bool)
(define-map authorized-settlement-agents principal bool)

;; Map to store transaction details
(define-map transactions
    uint
    {
        recipient: principal,
        amount: uint,
        memo: (string-ascii 100),
        status: uint,
        created-by: principal,
        created-at: uint
    }
)

;; Map to track approvals for each transaction
(define-map transaction-approvals
    { transaction-id: uint, role: uint }
    principal
)

;; private functions

;; Check if an address has a specific role
(define-private (has-role (role uint) (address principal))
    (if (is-eq role role-trader)
        (default-to false (map-get? authorized-traders address))
        (if (is-eq role role-risk-manager)
            (default-to false (map-get? authorized-risk-managers address))
            (if (is-eq role role-settlement-agent)
                (default-to false (map-get? authorized-settlement-agents address))
                false
            )
        )
    )
)

;; Get the role of the caller
(define-private (get-caller-role (caller principal))
    (if (default-to false (map-get? authorized-traders caller))
        (some role-trader)
        (if (default-to false (map-get? authorized-risk-managers caller))
            (some role-risk-manager)
            (if (default-to false (map-get? authorized-settlement-agents caller))
                (some role-settlement-agent)
                none
            )
        )
    )
)

;; Check if a transaction has all required approvals
(define-private (has-all-approvals (transaction-id uint))
    (and
        (is-some (map-get? transaction-approvals { transaction-id: transaction-id, role: role-trader }))
        (is-some (map-get? transaction-approvals { transaction-id: transaction-id, role: role-risk-manager }))
        (is-some (map-get? transaction-approvals { transaction-id: transaction-id, role: role-settlement-agent }))
    )
)

;; read only functions

;; Get transaction details
(define-read-only (get-transaction (transaction-id uint))
    (map-get? transactions transaction-id)
)

;; Get approval status for a specific role on a transaction
(define-read-only (get-approval (transaction-id uint) (role uint))
    (map-get? transaction-approvals { transaction-id: transaction-id, role: role })
)

;; Check if an address is a trader
(define-read-only (is-trader (address principal))
    (default-to false (map-get? authorized-traders address))
)

;; Check if an address is a risk manager
(define-read-only (is-risk-manager (address principal))
    (default-to false (map-get? authorized-risk-managers address))
)

;; Check if an address is a settlement agent
(define-read-only (is-settlement-agent (address principal))
    (default-to false (map-get? authorized-settlement-agents address))
)

;; Get current transaction nonce
(define-read-only (get-transaction-nonce)
    (var-get transaction-nonce)
)

;; Check if transaction has all required approvals
(define-read-only (check-all-approvals (transaction-id uint))
    (has-all-approvals transaction-id)
)

;; public functions

;; Initialize the contract with the three required roles
(define-public (add-trader (trader principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (default-to false (map-get? authorized-traders trader))) err-role-already-assigned)
        (ok (map-set authorized-traders trader true))
    )
)

(define-public (add-risk-manager (risk-manager principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (default-to false (map-get? authorized-risk-managers risk-manager))) err-role-already-assigned)
        (ok (map-set authorized-risk-managers risk-manager true))
    )
)

(define-public (add-settlement-agent (settlement-agent principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (default-to false (map-get? authorized-settlement-agents settlement-agent))) err-role-already-assigned)
        (ok (map-set authorized-settlement-agents settlement-agent true))
    )
)

;; Remove role functions
(define-public (remove-trader (trader principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-traders trader))
    )
)

(define-public (remove-risk-manager (risk-manager principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-risk-managers risk-manager))
    )
)

(define-public (remove-settlement-agent (settlement-agent principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-settlement-agents settlement-agent))
    )
)

;; Propose a new transaction (can be proposed by any authorized role)
(define-public (propose-transaction (recipient principal) (amount uint) (memo (string-ascii 100)))
    (let
        (
            (transaction-id (var-get transaction-nonce))
            (caller-role (get-caller-role tx-sender))
        )
        (asserts! (is-some caller-role) err-not-authorized)

        ;; Create the transaction
        (map-set transactions transaction-id
            {
                recipient: recipient,
                amount: amount,
                memo: memo,
                status: status-pending,
                created-by: tx-sender,
                created-at: stacks-block-height
            }
        )

        ;; Automatically approve for the creator's role
        (map-set transaction-approvals
            { transaction-id: transaction-id, role: (unwrap-panic caller-role) }
            tx-sender
        )

        ;; Increment nonce
        (var-set transaction-nonce (+ transaction-id u1))

        (ok transaction-id)
    )
)

;; Approve a transaction
(define-public (approve-transaction (transaction-id uint))
    (let
        (
            (transaction (unwrap! (map-get? transactions transaction-id) err-transaction-not-found))
            (caller-role (unwrap! (get-caller-role tx-sender) err-not-authorized))
        )
        ;; Check transaction is still pending
        (asserts! (is-eq (get status transaction) status-pending) err-already-executed)

        ;; Check if role hasn't already approved
        (asserts! (is-none (map-get? transaction-approvals { transaction-id: transaction-id, role: caller-role }))
                  err-already-approved)

        ;; Record the approval
        (map-set transaction-approvals
            { transaction-id: transaction-id, role: caller-role }
            tx-sender
        )

        (ok true)
    )
)

;; Execute a transaction (only if all three roles have approved)
(define-public (execute-transaction (transaction-id uint))
    (let
        (
            (transaction (unwrap! (map-get? transactions transaction-id) err-transaction-not-found))
        )
        ;; Check transaction is still pending
        (asserts! (is-eq (get status transaction) status-pending) err-already-executed)

        ;; Check all required approvals are present
        (asserts! (has-all-approvals transaction-id) err-insufficient-approvals)

        ;; Check contract has sufficient balance
        (asserts! (>= (stx-get-balance (as-contract tx-sender)) (get amount transaction))
                  err-insufficient-balance)

        ;; Mark transaction as executed
        (map-set transactions transaction-id
            (merge transaction { status: status-executed })
        )

        ;; Transfer the STX
        (try! (as-contract (stx-transfer? (get amount transaction) tx-sender (get recipient transaction))))

        (ok true)
    )
)

;; Cancel a transaction (only by contract owner)
(define-public (cancel-transaction (transaction-id uint))
    (let
        (
            (transaction (unwrap! (map-get? transactions transaction-id) err-transaction-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status transaction) status-pending) err-already-executed)

        (map-set transactions transaction-id
            (merge transaction { status: status-cancelled })
        )

        (ok true)
    )
)

;; Deposit STX to the contract
(define-public (deposit (amount uint))
    (stx-transfer? amount tx-sender (as-contract tx-sender))
)

;; Get contract balance
(define-read-only (get-balance)
    (stx-get-balance (as-contract tx-sender))
)
