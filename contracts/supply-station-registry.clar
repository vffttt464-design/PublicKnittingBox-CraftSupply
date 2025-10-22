;; Supply Station Registry Contract
;; Track yarn inventory by weight and color, needle sizes, notion availability, and storage condition

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var station-nonce uint u0)
(define-data-var yarn-inventory-nonce uint u0)

;; Data Maps
(define-map stations
  uint
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    manager: principal,
    condition: (string-ascii 50),
    is-active: bool,
    created-at: uint
  }
)

(define-map yarn-inventory
  uint
  {
    station-id: uint,
    yarn-type: (string-ascii 50),
    weight-grams: uint,
    color: (string-ascii 30),
    fiber-content: (string-ascii 100),
    quantity-skeins: uint,
    added-by: principal,
    added-at: uint
  }
)

(define-map needle-inventory
  { station-id: uint, size: (string-ascii 10) }
  {
    material: (string-ascii 30),
    quantity: uint,
    needle-type: (string-ascii 30)
  }
)

(define-map notion-inventory
  { station-id: uint, notion-name: (string-ascii 50) }
  {
    category: (string-ascii 30),
    quantity: uint,
    description: (string-ascii 200)
  }
)

(define-map station-managers
  { station-id: uint, manager: principal }
  bool
)

;; Read-only functions
(define-read-only (get-station (station-id uint))
  (map-get? stations station-id)
)

(define-read-only (get-yarn-inventory (inventory-id uint))
  (map-get? yarn-inventory inventory-id)
)

(define-read-only (get-needle-inventory (station-id uint) (size (string-ascii 10)))
  (map-get? needle-inventory { station-id: station-id, size: size })
)

(define-read-only (get-notion-inventory (station-id uint) (notion-name (string-ascii 50)))
  (map-get? notion-inventory { station-id: station-id, notion-name: notion-name })
)

(define-read-only (is-station-manager (station-id uint) (manager principal))
  (default-to false (map-get? station-managers { station-id: station-id, manager: manager }))
)

(define-read-only (get-station-nonce)
  (ok (var-get station-nonce))
)

(define-read-only (get-yarn-inventory-nonce)
  (ok (var-get yarn-inventory-nonce))
)

;; Private functions
(define-private (is-valid-station (station-id uint))
  (is-some (map-get? stations station-id))
)

;; Public functions
(define-public (register-station (name (string-ascii 100)) (location (string-ascii 200)) (condition (string-ascii 50)))
  (let
    (
      (station-id (var-get station-nonce))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (map-set stations
      station-id
      {
        name: name,
        location: location,
        manager: tx-sender,
        condition: condition,
        is-active: true,
        created-at: stacks-block-height
      }
    )
    (map-set station-managers { station-id: station-id, manager: tx-sender } true)
    (var-set station-nonce (+ station-id u1))
    (ok station-id)
  )
)

(define-public (add-yarn-to-station 
  (station-id uint) 
  (yarn-type (string-ascii 50))
  (weight-grams uint)
  (color (string-ascii 30))
  (fiber-content (string-ascii 100))
  (quantity-skeins uint)
)
  (let
    (
      (inventory-id (var-get yarn-inventory-nonce))
    )
    (asserts! (is-valid-station station-id) err-not-found)
    (asserts! (> weight-grams u0) err-invalid-input)
    (asserts! (> quantity-skeins u0) err-invalid-input)
    (map-set yarn-inventory
      inventory-id
      {
        station-id: station-id,
        yarn-type: yarn-type,
        weight-grams: weight-grams,
        color: color,
        fiber-content: fiber-content,
        quantity-skeins: quantity-skeins,
        added-by: tx-sender,
        added-at: stacks-block-height
      }
    )
    (var-set yarn-inventory-nonce (+ inventory-id u1))
    (ok inventory-id)
  )
)

(define-public (add-needles-to-station
  (station-id uint)
  (size (string-ascii 10))
  (material (string-ascii 30))
  (quantity uint)
  (needle-type (string-ascii 30))
)
  (begin
    (asserts! (is-valid-station station-id) err-not-found)
    (asserts! (> quantity u0) err-invalid-input)
    (match (map-get? needle-inventory { station-id: station-id, size: size })
      existing-needles
        (map-set needle-inventory
          { station-id: station-id, size: size }
          {
            material: material,
            quantity: (+ (get quantity existing-needles) quantity),
            needle-type: needle-type
          }
        )
      (map-set needle-inventory
        { station-id: station-id, size: size }
        {
          material: material,
          quantity: quantity,
          needle-type: needle-type
        }
      )
    )
    (ok true)
  )
)

(define-public (add-notions-to-station
  (station-id uint)
  (notion-name (string-ascii 50))
  (category (string-ascii 30))
  (quantity uint)
  (description (string-ascii 200))
)
  (begin
    (asserts! (is-valid-station station-id) err-not-found)
    (asserts! (> quantity u0) err-invalid-input)
    (match (map-get? notion-inventory { station-id: station-id, notion-name: notion-name })
      existing-notions
        (map-set notion-inventory
          { station-id: station-id, notion-name: notion-name }
          {
            category: category,
            quantity: (+ (get quantity existing-notions) quantity),
            description: description
          }
        )
      (map-set notion-inventory
        { station-id: station-id, notion-name: notion-name }
        {
          category: category,
          quantity: quantity,
          description: description
        }
      )
    )
    (ok true)
  )
)

(define-public (update-station-condition (station-id uint) (new-condition (string-ascii 50)))
  (let
    (
      (station (unwrap! (map-get? stations station-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get manager station)) (is-station-manager station-id tx-sender)) err-unauthorized)
    (map-set stations
      station-id
      (merge station { condition: new-condition })
    )
    (ok true)
  )
)

(define-public (deactivate-station (station-id uint))
  (let
    (
      (station (unwrap! (map-get? stations station-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get manager station)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (map-set stations
      station-id
      (merge station { is-active: false })
    )
    (ok true)
  )
)

(define-public (add-station-manager (station-id uint) (new-manager principal))
  (let
    (
      (station (unwrap! (map-get? stations station-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get manager station)) err-unauthorized)
    (map-set station-managers { station-id: station-id, manager: new-manager } true)
    (ok true)
  )
)

;; title: supply-station-registry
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

