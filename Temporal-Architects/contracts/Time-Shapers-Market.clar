;; Temporal Powers Marketplace Smart Contract
;; A decentralized marketplace for trading temporal manipulation abilities
;; Features: Escrow protection, dispute resolution, reputation system, and secure transactions

;; ERROR CONSTANTS

(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u101))
(define-constant ERR-RESOURCE-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT-SPECIFIED (err u104))
(define-constant ERR-ITEM-ALREADY-SOLD (err u105))
(define-constant ERR-CANNOT-PURCHASE-OWN-LISTING (err u106))
(define-constant ERR-INVALID-TIME-DURATION (err u107))
(define-constant ERR-INVALID-PRICE-AMOUNT (err u108))
(define-constant ERR-REVIEW-ALREADY-EXISTS (err u109))
(define-constant ERR-CANNOT-REVIEW-OWN-ITEM (err u110))
(define-constant ERR-INVALID-RATING-VALUE (err u111))
(define-constant ERR-DISPUTE-ALREADY-CREATED (err u112))
(define-constant ERR-DISPUTE-NOT-FOUND (err u113))
(define-constant ERR-DISPUTE-ALREADY-RESOLVED (err u114))
(define-constant ERR-ESCROW-TIME-EXPIRED (err u115))
(define-constant ERR-ESCROW-STILL-ACTIVE (err u116))

;; CONFIGURATION CONSTANTS

(define-constant contract-administrator tx-sender)
(define-constant platform-fee-rate u200)  ;; 2% = 200 basis points
(define-constant basis-points-total u10000)
(define-constant escrow-hold-duration u604800)  ;; 7 days in seconds

;; TEMPORAL ABILITY TYPES

(define-constant temporal-deceleration u1)    ;; Slow time
(define-constant temporal-acceleration u2)    ;; Speed up time  
(define-constant temporal-stasis u3)          ;; Freeze time
(define-constant temporal-reversal u4)        ;; Rewind time

;; DISPUTE RESOLUTION STATUS

(define-constant dispute-status-pending u1)
(define-constant dispute-resolved-favor-buyer u2)
(define-constant dispute-resolved-favor-seller u3)
(define-constant dispute-resolved-split-payment u4)

;; DATA STRUCTURES

;; Core marketplace listings
(define-map temporal-ability-listings
  { listing-identifier: uint }
  {
    seller-address: principal,
    ability-type: uint,
    effect-duration: uint,
    asking-price: uint,
    item-description: (string-ascii 256),
    is-available: bool,
    creation-timestamp: uint
  }
)

;; User account balances
(define-map user-account-balances
  { account-holder: principal }
  { current-balance: uint }
)

;; Purchased temporal abilities
(define-map acquired-temporal-powers
  { purchaser: principal, power-identifier: uint }
  {
    ability-type: uint,
    effect-duration: uint,
    acquisition-time: uint,
    expiration-time: uint,
    has-been-activated: bool,
    source-listing-id: uint,
    escrow-funds-released: bool
  }
)

;; User reputation and rating system
(define-map user-reputation-scores
  { user-address: principal }
  {
    completed-sales-count: uint,
    completed-purchases-count: uint,
    cumulative-rating-points: uint,
    total-reviews-received: uint,
    calculated-average-rating: uint
  }
)

;; User reviews and feedback
(define-map marketplace-reviews
  { reviewer-address: principal, reviewed-listing-id: uint }
  {
    assigned-rating: uint,
    written-feedback: (string-ascii 500),
    review-timestamp: uint,
    reviewed-seller: principal
  }
)

;; Escrow fund management
(define-map held-escrow-funds
  { buyer-address: principal, ability-identifier: uint }
  {
    escrowed-amount: uint,
    seller-address: principal,
    scheduled-release-time: uint,
    funds-have-been-released: bool
  }
)

;; Dispute management system
(define-map marketplace-disputes
  { dispute-identifier: uint }
  {
    disputing-buyer: principal,
    disputed-seller: principal,
    disputed-ability-id: uint,
    dispute-reasoning: (string-ascii 1000),
    current-status: uint,
    dispute-creation-time: uint,
    resolution-timestamp: (optional uint),
    admin-resolution-notes: (optional (string-ascii 1000))
  }
)

;; STATE VARIABLES

(define-data-var next-available-listing-id uint u1)
(define-data-var next-available-ability-id uint u1)
(define-data-var next-available-dispute-id uint u1)
(define-data-var total-marketplace-listings uint u0)
(define-data-var completed-sales-count uint u0)
(define-data-var accumulated-platform-revenue uint u0)
(define-data-var total-disputes-created uint u0)

;; UTILITY FUNCTIONS

(define-read-only (get-minimum-value (first-value uint) (second-value uint))
  (if (< first-value second-value) first-value second-value)
)

(define-read-only (retrieve-listing-details (listing-identifier uint))
  (map-get? temporal-ability-listings { listing-identifier: listing-identifier })
)

(define-read-only (get-user-current-balance (user-address principal))
  (default-to u0 (get current-balance (map-get? user-account-balances { account-holder: user-address })))
)

(define-read-only (retrieve-purchased-ability (buyer-address principal) (ability-identifier uint))
  (map-get? acquired-temporal-powers { purchaser: buyer-address, power-identifier: ability-identifier })
)

(define-read-only (get-user-reputation-data (user-address principal))
  (default-to 
    { completed-sales-count: u0, completed-purchases-count: u0, cumulative-rating-points: u0, total-reviews-received: u0, calculated-average-rating: u0 }
    (map-get? user-reputation-scores { user-address: user-address }))
)

(define-read-only (retrieve-user-review (reviewer-address principal) (listing-identifier uint))
  (map-get? marketplace-reviews { reviewer-address: reviewer-address, reviewed-listing-id: listing-identifier })
)

(define-read-only (get-escrow-details (buyer-address principal) (ability-identifier uint))
  (map-get? held-escrow-funds { buyer-address: buyer-address, ability-identifier: ability-identifier })
)

(define-read-only (retrieve-dispute-information (dispute-identifier uint))
  (map-get? marketplace-disputes { dispute-identifier: dispute-identifier })
)

(define-read-only (get-marketplace-statistics)
  {
    total-active-listings: (var-get total-marketplace-listings),
    completed-transactions: (var-get completed-sales-count),
    platform-revenue-earned: (var-get accumulated-platform-revenue),
    upcoming-listing-id: (var-get next-available-listing-id),
    dispute-cases-handled: (var-get total-disputes-created)
  }
)

(define-read-only (calculate-platform-fee (transaction-price uint))
  (/ (* transaction-price platform-fee-rate) basis-points-total)
)

(define-read-only (validate-temporal-ability-type (ability-type uint))
  (or (is-eq ability-type temporal-deceleration)
      (or (is-eq ability-type temporal-acceleration)
          (or (is-eq ability-type temporal-stasis)
              (is-eq ability-type temporal-reversal))))
)

(define-read-only (calculate-user-reputation-score (user-address principal))
  (let ((reputation-data (get-user-reputation-data user-address)))
    (if (is-eq (get total-reviews-received reputation-data) u0)
        u0
        (let ((base-rating-score (get calculated-average-rating reputation-data))
              (sales-experience-bonus (get-minimum-value (/ (get completed-sales-count reputation-data) u10) u5))
              (purchase-activity-bonus (get-minimum-value (/ (get completed-purchases-count reputation-data) u20) u3)))
          (+ base-rating-score sales-experience-bonus purchase-activity-bonus))))
)

(define-read-only (is-seller-highly-trusted (seller-address principal))
  (let ((reputation-score (calculate-user-reputation-score seller-address))
        (reputation-data (get-user-reputation-data seller-address)))
    (and (>= reputation-score u35) (>= (get completed-sales-count reputation-data) u5)))
)

(define-read-only (get-temporal-ability-display-name (ability-type uint))
  (if (is-eq ability-type temporal-deceleration)
      "Temporal Deceleration"
      (if (is-eq ability-type temporal-acceleration)
          "Temporal Acceleration"
          (if (is-eq ability-type temporal-stasis)
              "Temporal Stasis"
              (if (is-eq ability-type temporal-reversal)
                  "Temporal Reversal"
                  "Unknown Ability"))))
)

;; PRIVATE HELPER FUNCTIONS

(define-private (update-user-account-balance (user-address principal) (updated-balance uint))
  (map-set user-account-balances { account-holder: user-address } { current-balance: updated-balance })
)

(define-private (generate-next-listing-id)
  (let ((current-identifier (var-get next-available-listing-id)))
    (var-set next-available-listing-id (+ current-identifier u1))
    current-identifier)
)

(define-private (generate-next-ability-id)
  (let ((current-identifier (var-get next-available-ability-id)))
    (var-set next-available-ability-id (+ current-identifier u1))
    current-identifier)
)

(define-private (generate-next-dispute-id)
  (let ((current-identifier (var-get next-available-dispute-id)))
    (var-set next-available-dispute-id (+ current-identifier u1))
    current-identifier)
)

(define-private (increment-seller-reputation (seller-address principal))
  (let ((current-reputation (get-user-reputation-data seller-address)))
    (map-set user-reputation-scores 
      { user-address: seller-address }
      (merge current-reputation { completed-sales-count: (+ (get completed-sales-count current-reputation) u1) }))
    true)
)

(define-private (increment-buyer-reputation (buyer-address principal))
  (let ((current-reputation (get-user-reputation-data buyer-address)))
    (map-set user-reputation-scores 
      { user-address: buyer-address }
      (merge current-reputation { completed-purchases-count: (+ (get completed-purchases-count current-reputation) u1) }))
    true)
)

;; CORE MARKETPLACE FUNCTIONS

;; Create new temporal ability listing
(define-public (create-temporal-ability-listing (ability-type uint) (effect-duration uint) (asking-price uint) (item-description (string-ascii 256)))
  (let ((new-listing-id (generate-next-listing-id))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (validate-temporal-ability-type ability-type) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (> effect-duration u0) ERR-INVALID-TIME-DURATION)
    (asserts! (> asking-price u0) ERR-INVALID-PRICE-AMOUNT)
    (asserts! (<= (len item-description) u256) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (map-set temporal-ability-listings 
      { listing-identifier: new-listing-id }
      {
        seller-address: tx-sender,
        ability-type: ability-type,
        effect-duration: effect-duration,
        asking-price: asking-price,
        item-description: item-description,
        is-available: true,
        creation-timestamp: current-block-time
      }
    )
    
    (var-set total-marketplace-listings (+ (var-get total-marketplace-listings) u1))
    (ok new-listing-id)
  )
)

;; Purchase temporal ability with escrow protection
(define-public (purchase-temporal-ability (listing-identifier uint))
  (let ((listing-details (unwrap! (retrieve-listing-details listing-identifier) ERR-RESOURCE-NOT-FOUND))
        (buyer-current-balance (get-user-current-balance tx-sender))
        (total-price (get asking-price listing-details))
        (calculated-platform-fee (calculate-platform-fee total-price))
        (seller-payout-amount (- total-price calculated-platform-fee))
        (listing-seller (get seller-address listing-details))
        (new-ability-id (generate-next-ability-id))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND))
        (escrow-release-time (+ current-block-time escrow-hold-duration)))
    
    ;; Validation checks
    (asserts! (get is-available listing-details) ERR-ITEM-ALREADY-SOLD)
    (asserts! (not (is-eq tx-sender listing-seller)) ERR-CANNOT-PURCHASE-OWN-LISTING)
    (asserts! (>= buyer-current-balance total-price) ERR-INSUFFICIENT-BALANCE)
    
    ;; Transfer payment to contract escrow
    (try! (stx-transfer? total-price tx-sender (as-contract tx-sender)))
    
    ;; Update buyer account balance
    (update-user-account-balance tx-sender (- buyer-current-balance total-price))
    
    ;; Create escrow record
    (map-set held-escrow-funds
      { buyer-address: tx-sender, ability-identifier: new-ability-id }
      {
        escrowed-amount: seller-payout-amount,
        seller-address: listing-seller,
        scheduled-release-time: escrow-release-time,
        funds-have-been-released: false
      }
    )
    
    ;; Update platform revenue immediately
    (var-set accumulated-platform-revenue (+ (var-get accumulated-platform-revenue) calculated-platform-fee))
    
    ;; Mark listing as sold
    (map-set temporal-ability-listings
      { listing-identifier: listing-identifier }
      (merge listing-details { is-available: false })
    )
    
    ;; Record purchased ability
    (map-set acquired-temporal-powers
      { purchaser: tx-sender, power-identifier: new-ability-id }
      {
        ability-type: (get ability-type listing-details),
        effect-duration: (get effect-duration listing-details),
        acquisition-time: current-block-time,
        expiration-time: (+ current-block-time (get effect-duration listing-details)),
        has-been-activated: false,
        source-listing-id: listing-identifier,
        escrow-funds-released: false
      }
    )
    
    ;; Update user reputations
    (increment-seller-reputation listing-seller)
    (increment-buyer-reputation tx-sender)
    
    ;; Update marketplace statistics
    (var-set completed-sales-count (+ (var-get completed-sales-count) u1))
    
    (ok new-ability-id)
  )
)

;; Release escrowed funds after successful transaction
(define-public (release-escrowed-payment (buyer-address principal) (ability-identifier uint))
  (let ((escrow-details (unwrap! (get-escrow-details buyer-address ability-identifier) ERR-RESOURCE-NOT-FOUND))
        (ability-details (unwrap! (retrieve-purchased-ability buyer-address ability-identifier) ERR-RESOURCE-NOT-FOUND))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND)))
    
    ;; Authorization: buyer can release manually or auto-release after escrow period
    (asserts! (or (is-eq tx-sender buyer-address) 
                  (>= current-block-time (get scheduled-release-time escrow-details))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (get funds-have-been-released escrow-details)) ERR-ITEM-ALREADY-SOLD)
    
    ;; Transfer payment to seller
    (try! (as-contract (stx-transfer? (get escrowed-amount escrow-details) tx-sender (get seller-address escrow-details))))
    
    ;; Update escrow status
    (map-set held-escrow-funds
      { buyer-address: buyer-address, ability-identifier: ability-identifier }
      (merge escrow-details { funds-have-been-released: true })
    )
    
    ;; Update ability record
    (map-set acquired-temporal-powers
      { purchaser: buyer-address, power-identifier: ability-identifier }
      (merge ability-details { escrow-funds-released: true })
    )
    
    (ok true)
  )
)

;; Activate purchased temporal ability
(define-public (activate-temporal-power (ability-identifier uint))
  (let ((ability-details (unwrap! (retrieve-purchased-ability tx-sender ability-identifier) ERR-RESOURCE-NOT-FOUND))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND)))
    
    (asserts! (not (get has-been-activated ability-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= current-block-time (get expiration-time ability-details)) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Mark ability as activated
    (map-set acquired-temporal-powers
      { purchaser: tx-sender, power-identifier: ability-identifier }
      (merge ability-details { has-been-activated: true })
    )
    (ok {
      activated-ability-type: (get ability-type ability-details),
      effect-duration: (get effect-duration ability-details),
      activation-message: "Temporal manipulation power successfully activated!"
    })
  )
)

;; Cancel active listing (seller only)
(define-public (cancel-marketplace-listing (listing-identifier uint))
  (let ((listing-details (unwrap! (retrieve-listing-details listing-identifier) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get seller-address listing-details)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get is-available listing-details) ERR-ITEM-ALREADY-SOLD)
    
    (map-set temporal-ability-listings
      { listing-identifier: listing-identifier }
      (merge listing-details { is-available: false })
    )
    
    (ok true)
  )
)

;; DISPUTE RESOLUTION SYSTEM

;; Create dispute for problematic transaction
(define-public (initiate-marketplace-dispute (ability-identifier uint) (dispute-reasoning (string-ascii 1000)))
  (let ((ability-details (unwrap! (retrieve-purchased-ability tx-sender ability-identifier) ERR-RESOURCE-NOT-FOUND))
        (escrow-details (unwrap! (get-escrow-details tx-sender ability-identifier) ERR-RESOURCE-NOT-FOUND))
        (new-dispute-id (generate-next-dispute-id))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND)))
    
    ;; Validation: must be within escrow period
    (asserts! (< current-block-time (get scheduled-release-time escrow-details)) ERR-ESCROW-TIME-EXPIRED)
    (asserts! (not (get funds-have-been-released escrow-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= (len dispute-reasoning) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Create dispute record
    (map-set marketplace-disputes
      { dispute-identifier: new-dispute-id }
      {
        disputing-buyer: tx-sender,
        disputed-seller: (get seller-address escrow-details),
        disputed-ability-id: ability-identifier,
        dispute-reasoning: dispute-reasoning,
        current-status: dispute-status-pending,
        dispute-creation-time: current-block-time,
        resolution-timestamp: none,
        admin-resolution-notes: none
      }
    )
    
    (var-set total-disputes-created (+ (var-get total-disputes-created) u1))
    (ok new-dispute-id)
  )
)

;; Administrative dispute resolution
(define-public (resolve-marketplace-dispute (dispute-identifier uint) (resolution-decision uint) (admin-notes (string-ascii 1000)))
  (let ((dispute-details (unwrap! (retrieve-dispute-information dispute-identifier) ERR-RESOURCE-NOT-FOUND))
        (escrow-details (unwrap! (get-escrow-details (get disputing-buyer dispute-details) (get disputed-ability-id dispute-details)) ERR-RESOURCE-NOT-FOUND))
        (current-block-time (unwrap! (get-block-info? time (- block-height u1)) ERR-RESOURCE-NOT-FOUND)))
    
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get current-status dispute-details) dispute-status-pending) ERR-DISPUTE-ALREADY-RESOLVED)
    (asserts! (<= (len admin-notes) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Update dispute status
    (map-set marketplace-disputes
      { dispute-identifier: dispute-identifier }
      (merge dispute-details {
        current-status: resolution-decision,
        resolution-timestamp: (some current-block-time),
        admin-resolution-notes: (some admin-notes)
      })
    )
    
    ;; Handle fund distribution based on resolution decision
    (if (is-eq resolution-decision dispute-resolved-favor-buyer)
        ;; Full refund to buyer
        (try! (as-contract (stx-transfer? (get escrowed-amount escrow-details) tx-sender (get disputing-buyer dispute-details))))
        (if (is-eq resolution-decision dispute-resolved-favor-seller)
            ;; Full payment to seller
            (try! (as-contract (stx-transfer? (get escrowed-amount escrow-details) tx-sender (get disputed-seller dispute-details))))
            ;; Split payment 50/50
            (let ((split-amount (/ (get escrowed-amount escrow-details) u2)))
              (try! (as-contract (stx-transfer? split-amount tx-sender (get disputing-buyer dispute-details))))
              (try! (as-contract (stx-transfer? split-amount tx-sender (get disputed-seller dispute-details)))))))
    
    ;; Mark escrow as resolved
    (map-set held-escrow-funds
      { buyer-address: (get disputing-buyer dispute-details), ability-identifier: (get disputed-ability-id dispute-details) }
      (merge escrow-details { funds-have-been-released: true })
    )
    
    (ok true)
  )
)

;; FINANCIAL MANAGEMENT FUNCTIONS

;; Deposit STX to user account
(define-public (deposit-funds-to-account (deposit-amount uint))
  (begin
    (asserts! (> deposit-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (try! (stx-transfer? deposit-amount tx-sender (as-contract tx-sender)))
    (update-user-account-balance tx-sender (+ (get-user-current-balance tx-sender) deposit-amount))
    (ok true)
  )
)

;; Withdraw STX from user account
(define-public (withdraw-funds-from-account (withdrawal-amount uint))
  (let ((current-user-balance (get-user-current-balance tx-sender)))
    (asserts! (> withdrawal-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (<= withdrawal-amount current-user-balance) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender tx-sender)))
    (update-user-account-balance tx-sender (- current-user-balance withdrawal-amount))
    (ok true)
  )
)

;; Administrative function to collect platform fees
(define-public (withdraw-accumulated-platform-fees)
  (let ((total-fees (var-get accumulated-platform-revenue)))
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> total-fees u0) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (try! (as-contract (stx-transfer? total-fees tx-sender contract-administrator)))
    (var-set accumulated-platform-revenue u0)
    (ok total-fees)
  )
)

;; QUERY FUNCTIONS

;; Get active marketplace listings (placeholder for pagination)
(define-read-only (get-available-listings (page-offset uint) (items-per-page uint))
  (let ((maximum-listing-id (var-get next-available-listing-id)))
    (list))
)

;; Check if listing is currently active
(define-private (check-listing-availability (listing-identifier uint))
  (match (retrieve-listing-details listing-identifier)
    listing-data (get is-available listing-data)
    false)
)

;; Get user's purchased temporal abilities (placeholder)
(define-read-only (get-user-temporal-abilities (user-address principal))
  (let ((user-abilities (list)))
    user-abilities)
)

;; CONTRACT INITIALIZATION

;; One-time contract initialization
(define-public (initialize-marketplace-contract)
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (ok true)
  )
)