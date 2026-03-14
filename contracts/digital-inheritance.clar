;; Digital Inheritance System
;; A decentralized solution for managing digital wills and automated asset distribution to beneficiaries

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-percentage (err u105))
(define-constant err-will-locked (err u106))
(define-constant err-will-active (err u107))
(define-constant err-will-not-active (err u108))
(define-constant err-already-claimed (err u109))
(define-constant err-insufficient-balance (err u110))
(define-constant err-invalid-verifier (err u111))
(define-constant err-already-verified (err u112))
(define-constant err-total-exceeds (err u113))
(define-constant err-will-revoked (err u114))
(define-constant err-beneficiary-exists (err u115))

;; Data Variables
(define-data-var will-counter uint u0)
(define-data-var beneficiary-counter uint u0)

;; Data Maps

;; Main will storage
(define-map wills
  { will-id: uint }
  {
    creator: principal,
    total-amount: uint,
    created-at: uint,
    is-active: bool,
    is-locked: bool,
    is-revoked: bool,
    verification-threshold: uint,
    verification-count: uint,
    total-distributed: uint,
    beneficiary-count: uint
  }
)

;; Beneficiary information
(define-map beneficiaries
  { will-id: uint, beneficiary-id: uint }
  {
    beneficiary-address: principal,
    share-percentage: uint,
    allocated-amount: uint,
    has-claimed: bool,
    added-at: uint
  }
)

;; Will creator mapping
(define-map creator-will
  { creator: principal }
  { will-id: uint }
)

;; Beneficiary address to will mapping
(define-map beneficiary-will-map
  { beneficiary: principal, will-id: uint }
  { beneficiary-id: uint }
)

;; Verifiers for each will
(define-map will-verifiers
  { will-id: uint, verifier: principal }
  { is-authorized: bool, has-verified: bool, verified-at: uint }
)

;; Verification tracking
(define-map verifier-list
  { will-id: uint, index: uint }
  { verifier: principal }
)

;; Private Functions

;; Calculate beneficiary allocation
(define-private (calculate-allocation (total-amount uint) (percentage uint))
  (/ (* total-amount percentage) u100)
)

;; Check if caller is will creator
(define-private (is-will-creator (will-id uint) (caller principal))
  (match (map-get? wills { will-id: will-id })
    will-data (is-eq (get creator will-data) caller)
    false
  )
)

;; Validate percentage is within bounds
(define-private (is-valid-percentage (percentage uint))
  (and (> percentage u0) (<= percentage u100))
)

;; Get total allocated percentage for a will
(define-private (sum-beneficiary-percentages (will-id uint) (count uint))
  (let
    (
      (total (fold check-and-sum-percentage (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) u0))
    )
    total
  )
)

;; Helper for summing percentages
(define-private (check-and-sum-percentage (index uint) (sum uint))
  sum
)

;; Public Functions

;; Create a new will
(define-public (create-will (total-amount uint) (verification-threshold uint))
  (let
    (
      (new-will-id (+ (var-get will-counter) u1))
      (caller tx-sender)
    )
    (asserts! (> total-amount u0) err-invalid-amount)
    (asserts! (> verification-threshold u0) err-invalid-amount)
    (asserts! (is-none (map-get? creator-will { creator: caller })) err-already-exists)
    
    (map-set wills
      { will-id: new-will-id }
      {
        creator: caller,
        total-amount: total-amount,
        created-at: stacks-block-height,
        is-active: false,
        is-locked: false,
        is-revoked: false,
        verification-threshold: verification-threshold,
        verification-count: u0,
        total-distributed: u0,
        beneficiary-count: u0
      }
    )
    
    (map-set creator-will { creator: caller } { will-id: new-will-id })
    (var-set will-counter new-will-id)
    (ok new-will-id)
  )
)

;; Add a beneficiary to the will
(define-public (add-beneficiary (will-id uint) (beneficiary-address principal) (share-percentage uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
      (new-beneficiary-id (+ (get beneficiary-count will-data) u1))
      (allocated (calculate-allocation (get total-amount will-data) share-percentage))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    (asserts! (not (get is-revoked will-data)) err-will-revoked)
    (asserts! (is-valid-percentage share-percentage) err-invalid-percentage)
    (asserts! (is-none (map-get? beneficiary-will-map { beneficiary: beneficiary-address, will-id: will-id })) err-beneficiary-exists)
    
    (map-set beneficiaries
      { will-id: will-id, beneficiary-id: new-beneficiary-id }
      {
        beneficiary-address: beneficiary-address,
        share-percentage: share-percentage,
        allocated-amount: allocated,
        has-claimed: false,
        added-at: stacks-block-height
      }
    )
    
    (map-set beneficiary-will-map
      { beneficiary: beneficiary-address, will-id: will-id }
      { beneficiary-id: new-beneficiary-id }
    )
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { beneficiary-count: new-beneficiary-id })
    )
    
    (ok new-beneficiary-id)
  )
)

;; Add a verifier to the will
(define-public (add-verifier (will-id uint) (verifier principal))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    (asserts! (is-none (map-get? will-verifiers { will-id: will-id, verifier: verifier })) err-already-exists)
    
    (map-set will-verifiers
      { will-id: will-id, verifier: verifier }
      { is-authorized: true, has-verified: false, verified-at: u0 }
    )
    
    (ok true)
  )
)

;; Submit verification for a will
(define-public (submit-verification (will-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
      (verifier-data (unwrap! (map-get? will-verifiers { will-id: will-id, verifier: tx-sender }) err-invalid-verifier))
      (new-verification-count (+ (get verification-count will-data) u1))
    )
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-revoked will-data)) err-will-revoked)
    (asserts! (get is-authorized verifier-data) err-unauthorized)
    (asserts! (not (get has-verified verifier-data)) err-already-verified)
    
    (map-set will-verifiers
      { will-id: will-id, verifier: tx-sender }
      (merge verifier-data { has-verified: true, verified-at: stacks-block-height })
    )
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { verification-count: new-verification-count })
    )
    
    (ok new-verification-count)
  )
)

;; Activate will after verification threshold is met
(define-public (activate-will (will-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-revoked will-data)) err-will-revoked)
    (asserts! (>= (get verification-count will-data) (get verification-threshold will-data)) err-unauthorized)
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { is-active: true, is-locked: true })
    )
    
    (ok true)
  )
)

;; Beneficiary claims their inheritance
(define-public (claim-inheritance (will-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
      (beneficiary-mapping (unwrap! (map-get? beneficiary-will-map { beneficiary: tx-sender, will-id: will-id }) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries { will-id: will-id, beneficiary-id: (get beneficiary-id beneficiary-mapping) }) err-not-found))
      (claim-amount (get allocated-amount beneficiary-data))
      (new-total-distributed (+ (get total-distributed will-data) claim-amount))
    )
    (asserts! (get is-active will-data) err-will-not-active)
    (asserts! (not (get has-claimed beneficiary-data)) err-already-claimed)
    (asserts! (<= new-total-distributed (get total-amount will-data)) err-insufficient-balance)
    
    (map-set beneficiaries
      { will-id: will-id, beneficiary-id: (get beneficiary-id beneficiary-mapping) }
      (merge beneficiary-data { has-claimed: true })
    )
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { total-distributed: new-total-distributed })
    )
    
    (ok claim-amount)
  )
)

;; Update will amount (before activation)
(define-public (update-will-amount (will-id uint) (new-amount uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    (asserts! (> new-amount u0) err-invalid-amount)
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { total-amount: new-amount })
    )
    
    (ok true)
  )
)

;; Update beneficiary share percentage
(define-public (update-beneficiary-share (will-id uint) (beneficiary-id uint) (new-percentage uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries { will-id: will-id, beneficiary-id: beneficiary-id }) err-not-found))
      (new-allocated (calculate-allocation (get total-amount will-data) new-percentage))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    (asserts! (is-valid-percentage new-percentage) err-invalid-percentage)
    
    (map-set beneficiaries
      { will-id: will-id, beneficiary-id: beneficiary-id }
      (merge beneficiary-data { share-percentage: new-percentage, allocated-amount: new-allocated })
    )
    
    (ok true)
  )
)

;; Remove a beneficiary (before activation)
(define-public (remove-beneficiary (will-id uint) (beneficiary-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
      (beneficiary-data (unwrap! (map-get? beneficiaries { will-id: will-id, beneficiary-id: beneficiary-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    
    (map-delete beneficiaries { will-id: will-id, beneficiary-id: beneficiary-id })
    (map-delete beneficiary-will-map { beneficiary: (get beneficiary-address beneficiary-data), will-id: will-id })
    
    (ok true)
  )
)

;; Lock the will to prevent modifications
(define-public (lock-will (will-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    (asserts! (not (get is-locked will-data)) err-will-locked)
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { is-locked: true })
    )
    
    (ok true)
  )
)

;; Revoke the will (before activation)
(define-public (revoke-will (will-id uint))
  (let
    (
      (will-data (unwrap! (map-get? wills { will-id: will-id }) err-not-found))
    )
    (asserts! (is-will-creator will-id tx-sender) err-unauthorized)
    (asserts! (not (get is-active will-data)) err-will-active)
    
    (map-set wills
      { will-id: will-id }
      (merge will-data { is-revoked: true })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get will details
(define-read-only (get-will-details (will-id uint))
  (map-get? wills { will-id: will-id })
)

;; Get beneficiary information
(define-read-only (get-beneficiary-info (will-id uint) (beneficiary-id uint))
  (map-get? beneficiaries { will-id: will-id, beneficiary-id: beneficiary-id })
)

;; Get will ID for a creator
(define-read-only (get-creator-will (creator principal))
  (map-get? creator-will { creator: creator })
)

;; Get beneficiary ID for an address
(define-read-only (get-beneficiary-id (beneficiary principal) (will-id uint))
  (map-get? beneficiary-will-map { beneficiary: beneficiary, will-id: will-id })
)

;; Check if address is verifier
(define-read-only (get-verifier-status (will-id uint) (verifier principal))
  (map-get? will-verifiers { will-id: will-id, verifier: verifier })
)

;; Calculate beneficiary amount
(define-read-only (calculate-beneficiary-amount (will-id uint) (percentage uint))
  (match (map-get? wills { will-id: will-id })
    will-data (ok (calculate-allocation (get total-amount will-data) percentage))
    err-not-found
  )
)

;; Check if will can be activated
(define-read-only (can-activate-will (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data 
      (ok (and 
        (not (get is-active will-data))
        (not (get is-revoked will-data))
        (>= (get verification-count will-data) (get verification-threshold will-data))
      ))
    err-not-found
  )
)

;; Get total beneficiaries for a will
(define-read-only (get-beneficiary-count (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data (ok (get beneficiary-count will-data))
    err-not-found
  )
)

;; Get verification progress
(define-read-only (get-verification-progress (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data 
      (ok {
        current: (get verification-count will-data),
        required: (get verification-threshold will-data),
        is-ready: (>= (get verification-count will-data) (get verification-threshold will-data))
      })
    err-not-found
  )
)

;; Get distribution progress
(define-read-only (get-distribution-progress (will-id uint))
  (match (map-get? wills { will-id: will-id })
    will-data 
      (ok {
        total-amount: (get total-amount will-data),
        distributed: (get total-distributed will-data),
        remaining: (- (get total-amount will-data) (get total-distributed will-data))
      })
    err-not-found
  )
)

;; Check if beneficiary has claimed
(define-read-only (has-claimed (will-id uint) (beneficiary principal))
  (match (map-get? beneficiary-will-map { beneficiary: beneficiary, will-id: will-id })
    mapping
      (match (map-get? beneficiaries { will-id: will-id, beneficiary-id: (get beneficiary-id mapping) })
        beneficiary-data (ok (get has-claimed beneficiary-data))
        err-not-found
      )
    err-not-found
  )
)

;; Get current will counter
(define-read-only (get-will-counter)
  (ok (var-get will-counter))
)

;; title: digital-inheritance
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

