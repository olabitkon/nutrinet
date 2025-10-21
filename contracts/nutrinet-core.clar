;; title: nutrinet-core
;; version: 1.0.0
;; summary: Blockchain-based system for tracking verified supplements and nutrients
;; description: NutriNet core contract for managing supplements, batches, users, and consumption tracking

;; traits
;; No external traits used to keep contract simple

;; token definitions
;; No fungible tokens in this implementation - focus on data tracking

;; constants
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INSUFFICIENT-QUANTITY (err u104))
(define-constant ERR-EXPIRED-BATCH (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-USER-NOT-FOUND (err u107))

(define-constant CONTRACT-OWNER tx-sender)

;; data vars
(define-data-var supplement-id-nonce uint u0)
(define-data-var batch-id-nonce uint u0)
(define-data-var user-id-nonce uint u0)
(define-data-var consumption-id-nonce uint u0)
(define-data-var total-supplements uint u0)
(define-data-var total-batches uint u0)
(define-data-var total-users uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Supplement information storage
(define-map supplements
    { supplement-id: uint }
    {
        name: (string-ascii 100),
        description: (string-ascii 500),
        dosage-amount: uint,
        dosage-unit: (string-ascii 20),
        nutrient-type: (string-ascii 50),
        manufacturer: principal,
        verified: bool,
        created-at: uint,
        updated-at: uint
    }
)

;; Batch tracking for supplement production
(define-map batches
    { batch-id: uint }
    {
        supplement-id: uint,
        quantity: uint,
        expiration-date: uint,
        production-date: uint,
        batch-code: (string-ascii 50),
        manufacturer: principal,
        quality-verified: bool,
        remaining-quantity: uint
    }
)

;; User profile management
(define-map users
    { user-address: principal }
    {
        user-id: uint,
        name: (string-ascii 100),
        created-at: uint,
        total-consumptions: uint,
        verified-user: bool
    }
)

;; User consumption history tracking
(define-map consumption-history
    { consumption-id: uint }
    {
        user-address: principal,
        supplement-id: uint,
        batch-id: uint,
        consumed-at: uint,
        dosage-taken: uint,
        notes: (string-ascii 200)
    }
)

;; Authorized manufacturers list
(define-map authorized-manufacturers
    { manufacturer: principal }
    { authorized: bool, authorized-at: uint }
)

;; Nutrient daily values tracking
(define-map daily-nutrient-intake
    { user-address: principal, date: uint }
    {
        total-nutrients: uint,
        supplements-taken: uint,
        last-updated: uint
    }
)

;; Verification records for quality assurance
(define-map verification-records
    { supplement-id: uint, verifier: principal }
    {
        verified-at: uint,
        verification-notes: (string-ascii 300),
        quality-score: uint
    }
)

;; public functions

;; Initialize contract and register first manufacturer
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
        (map-set authorized-manufacturers 
            { manufacturer: tx-sender } 
            { authorized: true, authorized-at: stacks-block-height }
        )
        (ok true)
    )
)

;; Register a new supplement
(define-public (register-supplement (name (string-ascii 100)) (description (string-ascii 500)) 
                                   (dosage-amount uint) (dosage-unit (string-ascii 20)) 
                                   (nutrient-type (string-ascii 50)))
    (let (
        (new-id (+ (var-get supplement-id-nonce) u1))
        (manufacturer-authorized (default-to false (get authorized (map-get? authorized-manufacturers { manufacturer: tx-sender }))))
    )
        (asserts! (not (var-get contract-paused)) ERR-UNAUTHORIZED)
        (asserts! manufacturer-authorized ERR-UNAUTHORIZED)
        (asserts! (> (len name) u0) ERR-INVALID-INPUT)
        (asserts! (> dosage-amount u0) ERR-INVALID-INPUT)
        
        (map-set supplements
            { supplement-id: new-id }
            {
                name: name,
                description: description,
                dosage-amount: dosage-amount,
                dosage-unit: dosage-unit,
                nutrient-type: nutrient-type,
                manufacturer: tx-sender,
                verified: false,
                created-at: stacks-block-height,
                updated-at: stacks-block-height
            }
        )
        
        (var-set supplement-id-nonce new-id)
        (var-set total-supplements (+ (var-get total-supplements) u1))
        (ok new-id)
    )
)

;; Create a new batch for a supplement
(define-public (create-batch (supplement-id uint) (quantity uint) (expiration-date uint) (batch-code (string-ascii 50)))
    (let (
        (new-batch-id (+ (var-get batch-id-nonce) u1))
        (supplement-data (map-get? supplements { supplement-id: supplement-id }))
        (manufacturer-authorized (default-to false (get authorized (map-get? authorized-manufacturers { manufacturer: tx-sender }))))
    )
        (asserts! (not (var-get contract-paused)) ERR-UNAUTHORIZED)
        (asserts! manufacturer-authorized ERR-UNAUTHORIZED)
        (asserts! (is-some supplement-data) ERR-NOT-FOUND)
        (asserts! (> quantity u0) ERR-INVALID-INPUT)
        (asserts! (> expiration-date stacks-block-height) ERR-INVALID-INPUT)
        
        (map-set batches
            { batch-id: new-batch-id }
            {
                supplement-id: supplement-id,
                quantity: quantity,
                expiration-date: expiration-date,
                production-date: stacks-block-height,
                batch-code: batch-code,
                manufacturer: tx-sender,
                quality-verified: false,
                remaining-quantity: quantity
            }
        )
        
        (var-set batch-id-nonce new-batch-id)
        (var-set total-batches (+ (var-get total-batches) u1))
        (ok new-batch-id)
    )
)

;; Register a new user
(define-public (register-user (name (string-ascii 100)))
    (let (
        (new-user-id (+ (var-get user-id-nonce) u1))
        (existing-user (map-get? users { user-address: tx-sender }))
    )
        (asserts! (not (var-get contract-paused)) ERR-UNAUTHORIZED)
        (asserts! (is-none existing-user) ERR-ALREADY-EXISTS)
        (asserts! (> (len name) u0) ERR-INVALID-INPUT)
        
        (map-set users
            { user-address: tx-sender }
            {
                user-id: new-user-id,
                name: name,
                created-at: stacks-block-height,
                total-consumptions: u0,
                verified-user: false
            }
        )
        
        (var-set user-id-nonce new-user-id)
        (var-set total-users (+ (var-get total-users) u1))
        (ok new-user-id)
    )
)

;; Record supplement consumption by user
(define-public (record-consumption (supplement-id uint) (batch-id uint) (dosage-taken uint) (notes (string-ascii 200)))
    (let (
        (new-consumption-id (+ (var-get consumption-id-nonce) u1))
        (user-data (map-get? users { user-address: tx-sender }))
        (batch-data (map-get? batches { batch-id: batch-id }))
        (supplement-data (map-get? supplements { supplement-id: supplement-id }))
    )
        (asserts! (not (var-get contract-paused)) ERR-UNAUTHORIZED)
        (asserts! (is-some user-data) ERR-USER-NOT-FOUND)
        (asserts! (is-some batch-data) ERR-NOT-FOUND)
        (asserts! (is-some supplement-data) ERR-NOT-FOUND)
        (asserts! (> dosage-taken u0) ERR-INVALID-AMOUNT)
        
        ;; Check if batch is expired
        (asserts! (< stacks-block-height (unwrap-panic (get expiration-date batch-data))) ERR-EXPIRED-BATCH)
        
        ;; Check if sufficient quantity remains
        (asserts! (<= dosage-taken (unwrap-panic (get remaining-quantity batch-data))) ERR-INSUFFICIENT-QUANTITY)
        
        ;; Record consumption
        (map-set consumption-history
            { consumption-id: new-consumption-id }
            {
                user-address: tx-sender,
                supplement-id: supplement-id,
                batch-id: batch-id,
                consumed-at: stacks-block-height,
                dosage-taken: dosage-taken,
                notes: notes
            }
        )
        
        ;; Update batch remaining quantity
        (map-set batches
            { batch-id: batch-id }
            (merge (unwrap-panic batch-data) 
                   { remaining-quantity: (- (unwrap-panic (get remaining-quantity batch-data)) dosage-taken) }
            )
        )
        
        ;; Update user consumption count
        (map-set users
            { user-address: tx-sender }
            (merge (unwrap-panic user-data) 
                   { total-consumptions: (+ (unwrap-panic (get total-consumptions user-data)) u1) }
            )
        )
        
        ;; Update daily nutrient intake
        (let (
            (today (/ stacks-block-height u144)) ;; Approximate daily blocks
            (current-intake (map-get? daily-nutrient-intake { user-address: tx-sender, date: today }))
        )
            (map-set daily-nutrient-intake
                { user-address: tx-sender, date: today }
                (match current-intake
                    existing-intake (merge existing-intake 
                                          { total-nutrients: (+ (get total-nutrients existing-intake) dosage-taken),
                                            supplements-taken: (+ (get supplements-taken existing-intake) u1),
                                            last-updated: stacks-block-height })
                    { total-nutrients: dosage-taken,
                      supplements-taken: u1,
                      last-updated: stacks-block-height }
                )
            )
        )
        
        (var-set consumption-id-nonce new-consumption-id)
        (ok new-consumption-id)
    )
)

;; Verify supplement quality (authorized verifiers only)
(define-public (verify-supplement (supplement-id uint) (quality-score uint) (notes (string-ascii 300)))
    (let (
        (supplement-data (map-get? supplements { supplement-id: supplement-id }))
        (manufacturer-authorized (default-to false (get authorized (map-get? authorized-manufacturers { manufacturer: tx-sender }))))
    )
        (asserts! (not (var-get contract-paused)) ERR-UNAUTHORIZED)
        (asserts! manufacturer-authorized ERR-UNAUTHORIZED)
        (asserts! (is-some supplement-data) ERR-NOT-FOUND)
        (asserts! (<= quality-score u100) ERR-INVALID-INPUT)
        
        ;; Update supplement verification status
        (map-set supplements
            { supplement-id: supplement-id }
            (merge (unwrap-panic supplement-data) 
                   { verified: true, updated-at: stacks-block-height }
            )
        )
        
        ;; Record verification details
        (map-set verification-records
            { supplement-id: supplement-id, verifier: tx-sender }
            {
                verified-at: stacks-block-height,
                verification-notes: notes,
                quality-score: quality-score
            }
        )
        
        (ok true)
    )
)

;; Authorize a new manufacturer (contract owner only)
(define-public (authorize-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
        (map-set authorized-manufacturers
            { manufacturer: manufacturer }
            { authorized: true, authorized-at: stacks-block-height }
        )
        (ok true)
    )
)

;; Emergency pause contract (contract owner only)
(define-public (pause-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
        (var-set contract-paused true)
        (ok true)
    )
)

;; Resume contract operations (contract owner only)
(define-public (resume-contract)
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
        (var-set contract-paused false)
        (ok true)
    )
)

;; read only functions

;; Get supplement information
(define-read-only (get-supplement (supplement-id uint))
    (map-get? supplements { supplement-id: supplement-id })
)

;; Get batch information
(define-read-only (get-batch (batch-id uint))
    (map-get? batches { batch-id: batch-id })
)

;; Get user information
(define-read-only (get-user (user-address principal))
    (map-get? users { user-address: user-address })
)

;; Get consumption record
(define-read-only (get-consumption (consumption-id uint))
    (map-get? consumption-history { consumption-id: consumption-id })
)

;; Get daily nutrient intake
(define-read-only (get-daily-intake (user-address principal) (date uint))
    (map-get? daily-nutrient-intake { user-address: user-address, date: date })
)

;; Get verification record
(define-read-only (get-verification (supplement-id uint) (verifier principal))
    (map-get? verification-records { supplement-id: supplement-id, verifier: verifier })
)

;; Check if manufacturer is authorized
(define-read-only (is-authorized-manufacturer (manufacturer principal))
    (default-to false (get authorized (map-get? authorized-manufacturers { manufacturer: manufacturer })))
)

;; Get contract statistics
(define-read-only (get-contract-stats)
    {
        total-supplements: (var-get total-supplements),
        total-batches: (var-get total-batches),
        total-users: (var-get total-users),
        contract-paused: (var-get contract-paused)
    }
)

;; Get current nonce values
(define-read-only (get-nonces)
    {
        supplement-id-nonce: (var-get supplement-id-nonce),
        batch-id-nonce: (var-get batch-id-nonce),
        user-id-nonce: (var-get user-id-nonce),
        consumption-id-nonce: (var-get consumption-id-nonce)
    }
)

;; private functions

;; Check if batch is still valid (not expired)
(define-private (is-batch-valid (batch-id uint))
    (match (map-get? batches { batch-id: batch-id })
        batch-data (< stacks-block-height (get expiration-date batch-data))
        false
    )
)

;; Calculate total nutrients consumed by user
(define-private (calculate-user-total-nutrients (user-address principal))
    (match (map-get? users { user-address: user-address })
        user-data (get total-consumptions user-data)
        u0
    )
)

;; Validate supplement dosage amount
(define-private (is-valid-dosage (dosage uint))
    (and (> dosage u0) (<= dosage u10000))
)
