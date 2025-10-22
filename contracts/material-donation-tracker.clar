;; Material Donation Tracker Contract
;; Log yarn donations, manage destash contributions, and coordinate fiber type variety

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))

;; Data Variables
(define-data-var donation-nonce uint u0)
(define-data-var total-donations-weight uint u0)

;; Data Maps
(define-map donations
  uint
  {
    donor: principal,
    donation-type: (string-ascii 50),
    weight-grams: uint,
    fiber-type: (string-ascii 100),
    color: (string-ascii 30),
    quality-grade: (string-ascii 20),
    station-id: uint,
    verified: bool,
    donated-at: uint,
    notes: (string-ascii 200)
  }
)

(define-map donor-stats
  principal
  {
    total-donations: uint,
    total-weight-donated: uint,
    fiber-types-donated: uint,
    last-donation-at: uint,
    reputation-score: uint
  }
)

(define-map fiber-type-stats
  (string-ascii 100)
  {
    total-quantity: uint,
    total-weight: uint,
    unique-donors: uint,
    last-donated-at: uint
  }
)

(define-map station-donation-stats
  uint
  {
    total-donations-received: uint,
    total-weight-received: uint,
    unique-donors: uint,
    last-donation-at: uint
  }
)

(define-map donation-verification
  { donation-id: uint, verifier: principal }
  {
    verified-at: uint,
    verification-notes: (string-ascii 200)
  }
)

;; Read-only functions
(define-read-only (get-donation (donation-id uint))
  (map-get? donations donation-id)
)

(define-read-only (get-donor-stats (donor principal))
  (map-get? donor-stats donor)
)

(define-read-only (get-fiber-type-stats (fiber-type (string-ascii 100)))
  (map-get? fiber-type-stats fiber-type)
)

(define-read-only (get-station-donation-stats (station-id uint))
  (map-get? station-donation-stats station-id)
)

(define-read-only (get-total-donations-weight)
  (ok (var-get total-donations-weight))
)

(define-read-only (get-donation-nonce)
  (ok (var-get donation-nonce))
)

(define-read-only (get-donation-verification (donation-id uint) (verifier principal))
  (map-get? donation-verification { donation-id: donation-id, verifier: verifier })
)

;; Private functions
(define-private (update-donor-stats (donor principal) (weight uint) (fiber-type (string-ascii 100)))
  (let
    (
      (current-stats (default-to 
        { total-donations: u0, total-weight-donated: u0, fiber-types-donated: u0, last-donation-at: u0, reputation-score: u0 }
        (map-get? donor-stats donor)
      ))
    )
    (map-set donor-stats
      donor
      {
        total-donations: (+ (get total-donations current-stats) u1),
        total-weight-donated: (+ (get total-weight-donated current-stats) weight),
        fiber-types-donated: (+ (get fiber-types-donated current-stats) u1),
        last-donation-at: stacks-block-height,
        reputation-score: (+ (get reputation-score current-stats) u10)
      }
    )
  )
)

(define-private (update-fiber-type-stats (fiber-type (string-ascii 100)) (weight uint))
  (let
    (
      (current-stats (default-to
        { total-quantity: u0, total-weight: u0, unique-donors: u0, last-donated-at: u0 }
        (map-get? fiber-type-stats fiber-type)
      ))
    )
    (map-set fiber-type-stats
      fiber-type
      {
        total-quantity: (+ (get total-quantity current-stats) u1),
        total-weight: (+ (get total-weight current-stats) weight),
        unique-donors: (+ (get unique-donors current-stats) u1),
        last-donated-at: stacks-block-height
      }
    )
  )
)

(define-private (update-station-donation-stats (station-id uint) (weight uint))
  (let
    (
      (current-stats (default-to
        { total-donations-received: u0, total-weight-received: u0, unique-donors: u0, last-donation-at: u0 }
        (map-get? station-donation-stats station-id)
      ))
    )
    (map-set station-donation-stats
      station-id
      {
        total-donations-received: (+ (get total-donations-received current-stats) u1),
        total-weight-received: (+ (get total-weight-received current-stats) weight),
        unique-donors: (+ (get unique-donors current-stats) u1),
        last-donation-at: stacks-block-height
      }
    )
  )
)

;; Public functions
(define-public (log-donation
  (donation-type (string-ascii 50))
  (weight-grams uint)
  (fiber-type (string-ascii 100))
  (color (string-ascii 30))
  (quality-grade (string-ascii 20))
  (station-id uint)
  (notes (string-ascii 200))
)
  (let
    (
      (donation-id (var-get donation-nonce))
    )
    (asserts! (> weight-grams u0) err-invalid-input)
    (asserts! (> (len fiber-type) u0) err-invalid-input)
    (map-set donations
      donation-id
      {
        donor: tx-sender,
        donation-type: donation-type,
        weight-grams: weight-grams,
        fiber-type: fiber-type,
        color: color,
        quality-grade: quality-grade,
        station-id: station-id,
        verified: false,
        donated-at: stacks-block-height,
        notes: notes
      }
    )
    (update-donor-stats tx-sender weight-grams fiber-type)
    (update-fiber-type-stats fiber-type weight-grams)
    (update-station-donation-stats station-id weight-grams)
    (var-set total-donations-weight (+ (var-get total-donations-weight) weight-grams))
    (var-set donation-nonce (+ donation-id u1))
    (ok donation-id)
  )
)

(define-public (verify-donation (donation-id uint) (verification-notes (string-ascii 200)))
  (let
    (
      (donation (unwrap! (map-get? donations donation-id) err-not-found))
    )
    (asserts! (not (get verified donation)) err-invalid-input)
    (map-set donations
      donation-id
      (merge donation { verified: true })
    )
    (map-set donation-verification
      { donation-id: donation-id, verifier: tx-sender }
      {
        verified-at: stacks-block-height,
        verification-notes: verification-notes
      }
    )
    (ok true)
  )
)

(define-public (update-donation-quality (donation-id uint) (new-quality (string-ascii 20)))
  (let
    (
      (donation (unwrap! (map-get? donations donation-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get donor donation)) err-unauthorized)
    (map-set donations
      donation-id
      (merge donation { quality-grade: new-quality })
    )
    (ok true)
  )
)

(define-public (add-donation-notes (donation-id uint) (additional-notes (string-ascii 200)))
  (let
    (
      (donation (unwrap! (map-get? donations donation-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get donor donation)) err-unauthorized)
    (map-set donations
      donation-id
      (merge donation { notes: additional-notes })
    )
    (ok true)
  )
)

(define-public (increase-donor-reputation (donor principal) (points uint))
  (let
    (
      (current-stats (unwrap! (map-get? donor-stats donor) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set donor-stats
      donor
      (merge current-stats { reputation-score: (+ (get reputation-score current-stats) points) })
    )
    (ok true)
  )
)

;; title: material-donation-tracker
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

