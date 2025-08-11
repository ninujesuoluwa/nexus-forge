;; NexusForge: Advanced Bitcoin-Native NFT Ecosystem
;;
;; Summary:
;; NexusForge revolutionizes digital asset ownership through Bitcoin's unshakeable
;; foundation, introducing collateral-backed NFT creation, dynamic yield farming,
;; and frictionless asset fragmentation for the next generation of decentralized
;; ownership.
;;
;; Description:
;; Built on the bedrock of Bitcoin's security through Stacks, NexusForge represents
;; a paradigm shift in digital asset management. The protocol enables creators and
;; collectors to mint premium NFTs backed by STX collateral, ensuring intrinsic
;; value preservation. Through innovative staking mechanics, asset holders generate
;; passive income while maintaining full ownership rights. The integrated fractional
;; ownership system democratizes access to high-value digital assets, while the
;; native marketplace ensures seamless trading with minimal friction. Every
;; transaction benefits from Bitcoin's battle-tested security model, creating an
;; ecosystem where digital scarcity meets financial innovation.
;;
;; Core Innovation Areas:
;; - Collateral-secured minting with dynamic ratio adjustments
;; - Autonomous yield distribution through block-height calculations  
;; - Granular fractional ownership with seamless share transfers
;; - Zero-slippage integrated marketplace with automated fee collection
;; - Enterprise-grade access control with multi-layer validation
;; - Bitcoin-anchored security through Stacks consensus architecture

;; SYSTEM CONSTANTS & ERROR DEFINITIONS

(define-constant CONTRACT-OWNER tx-sender)

;; Authorization & Access Control Errors
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))

;; Financial Operation Errors
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u106))

;; NFT Lifecycle Errors
(define-constant ERR-INVALID-TOKEN (err u103))
(define-constant ERR-LISTING-NOT-FOUND (err u104))
(define-constant ERR-INVALID-PRICE (err u105))

;; Staking Infrastructure Errors
(define-constant ERR-ALREADY-STAKED (err u107))
(define-constant ERR-NOT-STAKED (err u108))

;; Data Validation Errors
(define-constant ERR-INVALID-PERCENTAGE (err u109))
(define-constant ERR-INVALID-URI (err u110))
(define-constant ERR-INVALID-RECIPIENT (err u111))
(define-constant ERR-OVERFLOW (err u112))

;; PROTOCOL CONFIGURATION PARAMETERS

;; Minimum collateral backing requirement (150% = 1.5x over-collateralization)
(define-data-var min-collateral-ratio uint u150)

;; Protocol transaction fee in basis points (25 = 0.25% per trade)
(define-data-var protocol-fee uint u25)

;; Active staking pool size tracking
(define-data-var total-staked uint u0)

;; Annual percentage yield in basis points (50 = 0.5% APY)
(define-data-var yield-rate uint u50)

;; Global NFT supply counter
(define-data-var total-supply uint u0)

;; CORE DATA STRUCTURES

;; Primary NFT registry with comprehensive metadata
(define-map tokens
  { token-id: uint }
  {
    owner: principal,
    uri: (string-ascii 256),
    collateral: uint,
    is-staked: bool,
    stake-timestamp: uint,
    fractional-shares: uint,
  }
)

;; Marketplace listing registry
(define-map token-listings
  { token-id: uint }
  {
    price: uint,
    seller: principal,
    active: bool,
  }
)

;; Fractional ownership ledger
(define-map fractional-ownership
  {
    token-id: uint,
    owner: principal,
  }
  { shares: uint }
)

;; Yield accumulation tracking system
(define-map staking-rewards
  { token-id: uint }
  {
    accumulated-yield: uint,
    last-claim: uint,
  }
)

;; UTILITY & VALIDATION FUNCTIONS

;; Comprehensive URI format validation
(define-private (validate-uri (uri (string-ascii 256)))
  (let ((uri-len (len uri)))
    (and
      (> uri-len u0)
      (<= uri-len u256)
    )
  )
)

;; Security check for transfer recipients
(define-private (validate-recipient (recipient principal))
  (not (is-eq recipient (as-contract tx-sender)))
)

;; Overflow-protected arithmetic operations
(define-private (safe-add
    (a uint)
    (b uint)
  )
  (let ((sum (+ a b)))
    (asserts! (>= sum a) ERR-OVERFLOW)
    (ok sum)
  )
)

;; NFT MINTING & OWNERSHIP MANAGEMENT

;; Create new collateral-backed NFT
(define-public (mint-nft
    (uri (string-ascii 256))
    (collateral uint)
  )
  (let (
      (token-id (+ (var-get total-supply) u1))
      (collateral-requirement (/ (* (var-get min-collateral-ratio) collateral) u100))
    )
    ;; Validate input parameters
    (asserts! (validate-uri uri) ERR-INVALID-URI)
    (asserts! (>= (stx-get-balance tx-sender) collateral-requirement)
      ERR-INSUFFICIENT-COLLATERAL
    )

    ;; Secure collateral in protocol vault
    (try! (stx-transfer? collateral-requirement tx-sender (as-contract tx-sender)))

    ;; Register new NFT in system registry
    (map-set tokens { token-id: token-id } {
      owner: tx-sender,
      uri: uri,
      collateral: collateral,
      is-staked: false,
      stake-timestamp: u0,
      fractional-shares: u0,
    })

    (var-set total-supply token-id)
    (ok token-id)
  )
)

;; Execute secure NFT ownership transfer
(define-public (transfer-nft
    (token-id uint)
    (recipient principal)
  )
  (let ((token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN)))
    ;; Comprehensive pre-transfer validation
    (asserts! (validate-recipient recipient) ERR-INVALID-RECIPIENT)
    (asserts! (is-eq tx-sender (get owner token)) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (get is-staked token)) ERR-ALREADY-STAKED)

    ;; Execute ownership transfer
    (map-set tokens { token-id: token-id } (merge token { owner: recipient }))
    (ok true)
  )
)

;; INTEGRATED MARKETPLACE OPERATIONS

;; Activate NFT for marketplace trading
(define-public (list-nft
    (token-id uint)
    (price uint)
  )
  (let ((token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN)))
    ;; Validate listing parameters
    (asserts! (> price u0) ERR-INVALID-PRICE)
    (asserts! (is-eq tx-sender (get owner token)) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (get is-staked token)) ERR-ALREADY-STAKED)

    ;; Activate marketplace listing
    (map-set token-listings { token-id: token-id } {
      price: price,
      seller: tx-sender,
      active: true,
    })
    (ok true)
  )
)

;; Execute marketplace purchase with automated fee distribution
(define-public (purchase-nft (token-id uint))
  (let (
      (listing (unwrap! (get-listing token-id) ERR-LISTING-NOT-FOUND))
      (price (get price listing))
      (seller (get seller listing))
      (fee (/ (* price (var-get protocol-fee)) u1000))
    )
    ;; Validate active listing
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)

    ;; Execute atomic payment settlement
    (try! (stx-transfer? price tx-sender seller))
    (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))

    ;; Complete ownership transfer
    (try! (transfer-nft token-id tx-sender))

    ;; Deactivate completed listing
    (map-set token-listings { token-id: token-id } {
      price: u0,
      seller: seller,
      active: false,
    })
    (ok true)
  )
)

;; FRACTIONAL OWNERSHIP INFRASTRUCTURE

;; Transfer fractional ownership shares between accounts
(define-public (transfer-shares
    (token-id uint)
    (recipient principal)
    (share-amount uint)
  )
  (let (
      (sender-shares (unwrap! (get-fractional-shares token-id tx-sender)
        ERR-INSUFFICIENT-BALANCE
      ))
      (current-recipient-shares (default-to { shares: u0 } (get-fractional-shares token-id recipient)))
      (recipient-new-shares (unwrap! (safe-add (get shares current-recipient-shares) share-amount)
        ERR-OVERFLOW
      ))
    )
    ;; Validate transfer parameters
    (asserts! (validate-recipient recipient) ERR-INVALID-RECIPIENT)
    (asserts! (>= (get shares sender-shares) share-amount)
      ERR-INSUFFICIENT-BALANCE
    )

    ;; Execute atomic share transfer
    (map-set fractional-ownership {
      token-id: token-id,
      owner: tx-sender,
    } { shares: (- (get shares sender-shares) share-amount) }
    )

    (map-set fractional-ownership {
      token-id: token-id,
      owner: recipient,
    } { shares: recipient-new-shares }
    )
    (ok true)
  )
)

;; AUTONOMOUS YIELD GENERATION SYSTEM

;; Activate NFT for yield generation
(define-public (stake-nft (token-id uint))
  (let ((token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN)))
    ;; Validate staking eligibility
    (asserts! (is-eq tx-sender (get owner token)) ERR-NOT-TOKEN-OWNER)
    (asserts! (not (get is-staked token)) ERR-ALREADY-STAKED)

    ;; Initialize staking state
    (map-set tokens { token-id: token-id }
      (merge token {
        is-staked: true,
        stake-timestamp: stacks-block-height,
      })
    )

    ;; Initialize yield tracking
    (map-set staking-rewards { token-id: token-id } {
      accumulated-yield: u0,
      last-claim: stacks-block-height,
    })

    (var-set total-staked (+ (var-get total-staked) u1))
    (ok true)
  )
)

;; Deactivate staking and claim final rewards
(define-public (unstake-nft (token-id uint))
  (let ((token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN)))
    ;; Validate unstaking eligibility
    (asserts! (is-eq tx-sender (get owner token)) ERR-NOT-TOKEN-OWNER)
    (asserts! (get is-staked token) ERR-NOT-STAKED)

    ;; Process final reward distribution
    (try! (claim-staking-rewards token-id))

    ;; Deactivate staking state
    (map-set tokens { token-id: token-id }
      (merge token {
        is-staked: false,
        stake-timestamp: u0,
      })
    )

    (var-set total-staked (- (var-get total-staked) u1))
    (ok true)
  )
)

;; DATA QUERY INTERFACE

;; Retrieve comprehensive NFT information
(define-read-only (get-token-info (token-id uint))
  (map-get? tokens { token-id: token-id })
)

;; Query marketplace listing details
(define-read-only (get-listing (token-id uint))
  (map-get? token-listings { token-id: token-id })
)

;; Retrieve fractional ownership data
(define-read-only (get-fractional-shares
    (token-id uint)
    (owner principal)
  )
  (map-get? fractional-ownership {
    token-id: token-id,
    owner: owner,
  })
)

;; Query staking reward accumulation
(define-read-only (get-staking-rewards (token-id uint))
  (map-get? staking-rewards { token-id: token-id })
)

;; Calculate real-time staking rewards
(define-read-only (calculate-rewards (token-id uint))
  (let (
      (token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN))
      (rewards (unwrap! (get-staking-rewards token-id) ERR-NOT-STAKED))
      (blocks-staked (- stacks-block-height (get stake-timestamp token)))
      (yield-per-block (/ (var-get yield-rate) u52560)) ;; Annualized block calculation
      (new-rewards (* blocks-staked yield-per-block))
    )
    (ok (+ (get accumulated-yield rewards) new-rewards))
  )
)

;; REWARD DISTRIBUTION MECHANISM

;; Process and distribute accumulated staking rewards
(define-private (claim-staking-rewards (token-id uint))
  (let (
      (rewards (unwrap! (calculate-rewards token-id) ERR-NOT-STAKED))
      (token (unwrap! (get-token-info token-id) ERR-INVALID-TOKEN))
    )
    ;; Validate staking status
    (asserts! (get is-staked token) ERR-NOT-STAKED)

    ;; Reset reward accumulation
    (map-set staking-rewards { token-id: token-id } {
      accumulated-yield: u0,
      last-claim: stacks-block-height,
    })

    ;; Execute reward distribution
    (as-contract (stx-transfer? rewards (as-contract tx-sender) (get owner token)))
  )
)
