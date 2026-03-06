;; Blockchain-Based Public Transport Subsidy System
;; A decentralized platform for transparent distribution of government transport subsidies

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-not-registered (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-insufficient-pool (err u106))
(define-constant err-not-eligible (err u107))
(define-constant err-claim-limit-exceeded (err u108))
(define-constant err-invalid-status (err u109))
(define-constant err-program-inactive (err u110))
(define-constant err-citizen-suspended (err u111))
(define-constant err-allocation-exceeded (err u112))
(define-constant err-already-claimed-this-period (err u113))
(define-constant err-invalid-period (err u114))

;; Data Variables
(define-data-var total-subsidy-pool uint u0)
(define-data-var total-distributed uint u0)
(define-data-var monthly-allocation-per-citizen uint u50000000) ;; 50 STX in micro-STX
(define-data-var total-registered-citizens uint u0)
(define-data-var total-active-citizens uint u0)
(define-data-var subsidy-program-active bool true)
(define-data-var current-distribution-period uint u1)
(define-data-var max-claims-per-period uint u1)
(define-data-var total-authorities uint u0)
(define-data-var emergency-pause bool false)

;; Data Maps
(define-map transport-authorities
  principal
  {
    active: bool,
    registered-at: uint,
    total-funded: uint,
    authority-name: (string-ascii 50)
  }
)

(define-map citizens
  principal
  {
    eligible: bool,
    registered-at: uint,
    balance: uint,
    total-claimed: uint,
    last-claim-block: uint,
    claim-count: uint,
    suspended: bool,
    citizen-category: (string-ascii 20),
    last-claim-period: uint
  }
)

(define-map claim-history
  { citizen: principal, claim-id: uint }
  {
    amount: uint,
    claimed-at: uint,
    period: uint,
    claim-type: (string-ascii 20)
  }
)

(define-map period-claims
  { citizen: principal, period: uint }
  { total-claimed: uint, claim-count: uint }
)

(define-map citizen-claim-counter
  principal
  uint
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authority (account principal))
  (default-to false (get active (map-get? transport-authorities account)))
)

(define-private (is-citizen-eligible (account principal))
  (match (map-get? citizens account)
    citizen-data (and (get eligible citizen-data) (not (get suspended citizen-data)))
    false
  )
)

(define-private (get-balance-internal (account principal))
  (default-to u0 (get balance (map-get? citizens account)))
)

(define-private (increment-claim-counter (citizen principal))
  (let
    (
      (current-count (default-to u0 (map-get? citizen-claim-counter citizen)))
    )
    (map-set citizen-claim-counter citizen (+ current-count u1))
    (+ current-count u1)
  )
)

(define-private (check-period-claim-limit (citizen principal) (period uint))
  (let
    (
      (period-data (default-to { total-claimed: u0, claim-count: u0 }
                               (map-get? period-claims { citizen: citizen, period: period })))
    )
    (< (get claim-count period-data) (var-get max-claims-per-period))
  )
)

(define-private (update-period-claims (citizen principal) (period uint) (amount uint))
  (let
    (
      (current-data (default-to { total-claimed: u0, claim-count: u0 }
                                (map-get? period-claims { citizen: citizen, period: period })))
    )
    (map-set period-claims
      { citizen: citizen, period: period }
      {
        total-claimed: (+ (get total-claimed current-data) amount),
        claim-count: (+ (get claim-count current-data) u1)
      }
    )
  )
)

;; Public Functions - Authority Management
(define-public (initialize-authority (authority principal) (name (string-ascii 50)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? transport-authorities authority)) err-already-registered)
    (map-set transport-authorities authority
      {
        active: true,
        registered-at: burn-block-height,
        total-funded: u0,
        authority-name: name
      }
    )
    (var-set total-authorities (+ (var-get total-authorities) u1))
    (ok true)
  )
)

(define-public (deactivate-authority (authority principal))
  (let
    (
      (authority-data (unwrap! (map-get? transport-authorities authority) err-not-registered))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (map-set transport-authorities authority (merge authority-data { active: false }))
    (ok true)
  )
)

;; Public Functions - Funding
(define-public (fund-subsidy-pool (amount uint))
  (let
    (
      (authority-data (unwrap! (map-get? transport-authorities tx-sender) err-not-authorized))
    )
    (asserts! (get active authority-data) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set total-subsidy-pool (+ (var-get total-subsidy-pool) amount))
    (map-set transport-authorities tx-sender
      (merge authority-data { total-funded: (+ (get total-funded authority-data) amount) })
    )
    (ok true)
  )
)

;; Public Functions - Citizen Management
(define-public (register-citizen (citizen principal) (category (string-ascii 20)))
  (begin
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (asserts! (is-none (map-get? citizens citizen)) err-already-registered)
    (map-set citizens citizen
      {
        eligible: true,
        registered-at: burn-block-height,
        balance: u0,
        total-claimed: u0,
        last-claim-block: u0,
        claim-count: u0,
        suspended: false,
        citizen-category: category,
        last-claim-period: u0
      }
    )
    (var-set total-registered-citizens (+ (var-get total-registered-citizens) u1))
    (var-set total-active-citizens (+ (var-get total-active-citizens) u1))
    (ok true)
  )
)

(define-public (suspend-citizen (citizen principal))
  (let
    (
      (citizen-data (unwrap! (map-get? citizens citizen) err-not-registered))
    )
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (map-set citizens citizen (merge citizen-data { suspended: true, eligible: false }))
    (var-set total-active-citizens (- (var-get total-active-citizens) u1))
    (ok true)
  )
)

(define-public (reactivate-citizen (citizen principal))
  (let
    (
      (citizen-data (unwrap! (map-get? citizens citizen) err-not-registered))
    )
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (asserts! (get suspended citizen-data) err-invalid-status)
    (map-set citizens citizen (merge citizen-data { suspended: false, eligible: true }))
    (var-set total-active-citizens (+ (var-get total-active-citizens) u1))
    (ok true)
  )
)

;; Public Functions - Subsidy Allocation
(define-public (allocate-subsidy (citizen principal) (amount uint))
  (let
    (
      (citizen-data (unwrap! (map-get? citizens citizen) err-not-registered))
    )
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (asserts! (is-citizen-eligible citizen) err-not-eligible)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount (var-get total-subsidy-pool)) err-insufficient-pool)
    (map-set citizens citizen
      (merge citizen-data { balance: (+ (get balance citizen-data) amount) })
    )
    (var-set total-subsidy-pool (- (var-get total-subsidy-pool) amount))
    (ok true)
  )
)

(define-public (allocate-monthly-subsidy (citizen principal))
  (let
    (
      (citizen-data (unwrap! (map-get? citizens citizen) err-not-registered))
      (allocation-amount (var-get monthly-allocation-per-citizen))
    )
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (asserts! (is-citizen-eligible citizen) err-not-eligible)
    (asserts! (<= allocation-amount (var-get total-subsidy-pool)) err-insufficient-pool)
    (map-set citizens citizen
      (merge citizen-data { balance: (+ (get balance citizen-data) allocation-amount) })
    )
    (var-set total-subsidy-pool (- (var-get total-subsidy-pool) allocation-amount))
    (ok true)
  )
)

;; Public Functions - Subsidy Claims
(define-public (claim-subsidy (amount uint) (claim-type (string-ascii 20)))
  (let
    (
      (citizen-data (unwrap! (map-get? citizens tx-sender) err-not-registered))
      (current-period (var-get current-distribution-period))
      (claim-id (increment-claim-counter tx-sender))
    )
    (asserts! (var-get subsidy-program-active) err-program-inactive)
    (asserts! (not (var-get emergency-pause)) err-program-inactive)
    (asserts! (is-citizen-eligible tx-sender) err-not-eligible)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount (get balance citizen-data)) err-insufficient-balance)
    (asserts! (check-period-claim-limit tx-sender current-period) err-already-claimed-this-period)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (map-set citizens tx-sender
      (merge citizen-data
        {
          balance: (- (get balance citizen-data) amount),
          total-claimed: (+ (get total-claimed citizen-data) amount),
          last-claim-block: burn-block-height,
          claim-count: (+ (get claim-count citizen-data) u1),
          last-claim-period: current-period
        }
      )
    )
    (map-set claim-history
      { citizen: tx-sender, claim-id: claim-id }
      {
        amount: amount,
        claimed-at: burn-block-height,
        period: current-period,
        claim-type: claim-type
      }
    )
    (update-period-claims tx-sender current-period amount)
    (var-set total-distributed (+ (var-get total-distributed) amount))
    (ok claim-id)
  )
)

;; Public Functions - Configuration
(define-public (set-monthly-allocation (amount uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (var-set monthly-allocation-per-citizen amount)
    (ok true)
  )
)

(define-public (toggle-program-status)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set subsidy-program-active (not (var-get subsidy-program-active)))
    (ok (var-get subsidy-program-active))
  )
)

(define-public (advance-distribution-period)
  (begin
    (asserts! (or (is-contract-owner) (is-authority tx-sender)) err-not-authorized)
    (var-set current-distribution-period (+ (var-get current-distribution-period) u1))
    (ok (var-get current-distribution-period))
  )
)

(define-public (set-max-claims-per-period (max-claims uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> max-claims u0) err-invalid-amount)
    (var-set max-claims-per-period max-claims)
    (ok true)
  )
)

(define-public (toggle-emergency-pause)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set emergency-pause (not (var-get emergency-pause)))
    (ok (var-get emergency-pause))
  )
)

;; Read-only Functions - Citizen Queries
(define-read-only (get-citizen-info (citizen principal))
  (map-get? citizens citizen)
)

(define-read-only (get-citizen-balance (citizen principal))
  (ok (default-to u0 (get balance (map-get? citizens citizen))))
)

(define-read-only (is-eligible (citizen principal))
  (ok (is-citizen-eligible citizen))
)

(define-read-only (get-claim-record (citizen principal) (claim-id uint))
  (map-get? claim-history { citizen: citizen, claim-id: claim-id })
)

(define-read-only (get-period-claim-info (citizen principal) (period uint))
  (map-get? period-claims { citizen: citizen, period: period })
)

;; Read-only Functions - Authority Queries
(define-read-only (get-authority-info (authority principal))
  (map-get? transport-authorities authority)
)

(define-read-only (is-registered-authority (authority principal))
  (ok (is-authority authority))
)

;; Read-only Functions - Program Statistics
(define-read-only (get-total-subsidy-pool)
  (ok (var-get total-subsidy-pool))
)

(define-read-only (get-total-distributed)
  (ok (var-get total-distributed))
)

(define-read-only (get-monthly-allocation)
  (ok (var-get monthly-allocation-per-citizen))
)

(define-read-only (get-total-registered-citizens)
  (ok (var-get total-registered-citizens))
)

(define-read-only (get-total-active-citizens)
  (ok (var-get total-active-citizens))
)

(define-read-only (get-program-status)
  (ok (var-get subsidy-program-active))
)

(define-read-only (get-current-period)
  (ok (var-get current-distribution-period))
)

(define-read-only (get-max-claims-per-period)
  (ok (var-get max-claims-per-period))
)

(define-read-only (get-emergency-status)
  (ok (var-get emergency-pause))
)

(define-read-only (get-program-stats)
  (ok {
    total-pool: (var-get total-subsidy-pool),
    total-distributed: (var-get total-distributed),
    total-citizens: (var-get total-registered-citizens),
    active-citizens: (var-get total-active-citizens),
    monthly-allocation: (var-get monthly-allocation-per-citizen),
    program-active: (var-get subsidy-program-active),
    current-period: (var-get current-distribution-period),
    total-authorities: (var-get total-authorities),
    emergency-pause: (var-get emergency-pause)
  })
)

(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: transport-subsidy
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

