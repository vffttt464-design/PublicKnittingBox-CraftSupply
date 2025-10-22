;; Fiber Arts Rewards Contract
;; Token incentives for yarn donors, pattern contributors, and knitting circle organizers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-already-claimed (err u104))

;; Reward multipliers
(define-constant points-donation u100)
(define-constant points-pattern-share u200)
(define-constant points-workshop-organize u300)
(define-constant points-workshop-attend u50)
(define-constant points-project-complete u150)

;; Data Variables
(define-data-var total-tokens-distributed uint u0)
(define-data-var achievement-nonce uint u0)

;; Data Maps
(define-map token-balances
  principal
  uint
)

(define-map reward-history
  { recipient: principal, transaction-id: uint }
  {
    amount: uint,
    reason: (string-ascii 100),
    timestamp: uint
  }
)

(define-map achievements
  uint
  {
    name: (string-ascii 100),
    description: (string-ascii 200),
    token-reward: uint,
    requirement-type: (string-ascii 50),
    requirement-count: uint,
    is-active: bool
  }
)

(define-map user-achievements
  { user: principal, achievement-id: uint }
  {
    claimed-at: uint,
    progress: uint
  }
)

(define-map milestone-tracking
  { user: principal, activity-type: (string-ascii 50) }
  {
    count: uint,
    last-updated: uint
  }
)

(define-map redemption-requests
  { user: principal, request-id: uint }
  {
    token-amount: uint,
    redemption-type: (string-ascii 50),
    status: (string-ascii 20),
    requested-at: uint,
    processed-at: uint
  }
)

;; Read-only functions
(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? token-balances account)))
)

(define-read-only (get-total-tokens-distributed)
  (ok (var-get total-tokens-distributed))
)

(define-read-only (get-achievement (achievement-id uint))
  (map-get? achievements achievement-id)
)

(define-read-only (get-user-achievement (user principal) (achievement-id uint))
  (map-get? user-achievements { user: user, achievement-id: achievement-id })
)

(define-read-only (get-milestone-progress (user principal) (activity-type (string-ascii 50)))
  (map-get? milestone-tracking { user: user, activity-type: activity-type })
)

(define-read-only (get-redemption-request (user principal) (request-id uint))
  (map-get? redemption-requests { user: user, request-id: request-id })
)

;; Private functions
(define-private (mint-tokens (recipient principal) (amount uint))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances recipient)))
    )
    (map-set token-balances recipient (+ current-balance amount))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) amount))
    (ok true)
  )
)

(define-private (update-milestone (user principal) (activity-type (string-ascii 50)))
  (let
    (
      (current-milestone (default-to
        { count: u0, last-updated: u0 }
        (map-get? milestone-tracking { user: user, activity-type: activity-type })
      ))
    )
    (map-set milestone-tracking
      { user: user, activity-type: activity-type }
      {
        count: (+ (get count current-milestone) u1),
        last-updated: stacks-block-height
      }
    )
    true
  )
)

;; Public functions
(define-public (reward-donation (donor principal) (weight-multiplier uint))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances donor)))
      (reward-amount (* points-donation weight-multiplier))
    )
    (asserts! (> weight-multiplier u0) err-invalid-input)
    (map-set token-balances donor (+ current-balance reward-amount))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) reward-amount))
    (update-milestone donor "donation")
    (ok reward-amount)
  )
)

(define-public (reward-pattern-contribution (contributor principal))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances contributor)))
    )
    (map-set token-balances contributor (+ current-balance points-pattern-share))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) points-pattern-share))
    (update-milestone contributor "pattern-share")
    (ok points-pattern-share)
  )
)

(define-public (reward-workshop-organizer (organizer principal) (participants-count uint))
  (let
    (
      (reward-amount (+ points-workshop-organize (* participants-count u10)))
      (current-balance (default-to u0 (map-get? token-balances organizer)))
    )
    (asserts! (> participants-count u0) err-invalid-input)
    (map-set token-balances organizer (+ current-balance reward-amount))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) reward-amount))
    (update-milestone organizer "workshop-organize")
    (ok reward-amount)
  )
)

(define-public (reward-workshop-attendance (participant principal))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances participant)))
    )
    (map-set token-balances participant (+ current-balance points-workshop-attend))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) points-workshop-attend))
    (update-milestone participant "workshop-attend")
    (ok points-workshop-attend)
  )
)

(define-public (reward-project-completion (crafter principal))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances crafter)))
    )
    (map-set token-balances crafter (+ current-balance points-project-complete))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) points-project-complete))
    (update-milestone crafter "project-complete")
    (ok points-project-complete)
  )
)

(define-public (create-achievement
  (name (string-ascii 100))
  (description (string-ascii 200))
  (token-reward uint)
  (requirement-type (string-ascii 50))
  (requirement-count uint)
)
  (let
    (
      (achievement-id (var-get achievement-nonce))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> token-reward u0) err-invalid-input)
    (map-set achievements
      achievement-id
      {
        name: name,
        description: description,
        token-reward: token-reward,
        requirement-type: requirement-type,
        requirement-count: requirement-count,
        is-active: true
      }
    )
    (var-set achievement-nonce (+ achievement-id u1))
    (ok achievement-id)
  )
)

(define-public (claim-achievement (achievement-id uint))
  (let
    (
      (achievement (unwrap! (map-get? achievements achievement-id) err-not-found))
      (user-progress (default-to { count: u0, last-updated: u0 }
        (map-get? milestone-tracking { user: tx-sender, activity-type: (get requirement-type achievement) })
      ))
      (current-balance (default-to u0 (map-get? token-balances tx-sender)))
      (reward (get token-reward achievement))
    )
    (asserts! (get is-active achievement) err-invalid-input)
    (asserts! (is-none (map-get? user-achievements { user: tx-sender, achievement-id: achievement-id })) err-already-claimed)
    (asserts! (>= (get count user-progress) (get requirement-count achievement)) err-invalid-input)
    (map-set token-balances tx-sender (+ current-balance reward))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) reward))
    (map-set user-achievements
      { user: tx-sender, achievement-id: achievement-id }
      {
        claimed-at: stacks-block-height,
        progress: (get count user-progress)
      }
    )
    (ok true)
  )
)

(define-public (transfer-tokens (recipient principal) (amount uint))
  (let
    (
      (sender-balance (default-to u0 (map-get? token-balances tx-sender)))
    )
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-input)
    (map-set token-balances tx-sender (- sender-balance amount))
    (map-set token-balances recipient (+ (default-to u0 (map-get? token-balances recipient)) amount))
    (ok true)
  )
)

(define-public (request-redemption (token-amount uint) (redemption-type (string-ascii 50)) (request-id uint))
  (let
    (
      (user-balance (default-to u0 (map-get? token-balances tx-sender)))
    )
    (asserts! (>= user-balance token-amount) err-insufficient-balance)
    (asserts! (> token-amount u0) err-invalid-input)
    (map-set redemption-requests
      { user: tx-sender, request-id: request-id }
      {
        token-amount: token-amount,
        redemption-type: redemption-type,
        status: "pending",
        requested-at: stacks-block-height,
        processed-at: u0
      }
    )
    (ok true)
  )
)

(define-public (process-redemption (user principal) (request-id uint) (approve bool))
  (let
    (
      (request (unwrap! (map-get? redemption-requests { user: user, request-id: request-id }) err-not-found))
      (user-balance (default-to u0 (map-get? token-balances user)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (if approve
      (begin
        (asserts! (>= user-balance (get token-amount request)) err-insufficient-balance)
        (map-set token-balances user (- user-balance (get token-amount request)))
        (map-set redemption-requests
          { user: user, request-id: request-id }
          (merge request { status: "approved", processed-at: stacks-block-height })
        )
      )
      (map-set redemption-requests
        { user: user, request-id: request-id }
        (merge request { status: "rejected", processed-at: stacks-block-height })
      )
    )
    (ok true)
  )
)

(define-public (bonus-reward (recipient principal) (amount uint) (reason (string-ascii 100)))
  (let
    (
      (current-balance (default-to u0 (map-get? token-balances recipient)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-input)
    (map-set token-balances recipient (+ current-balance amount))
    (var-set total-tokens-distributed (+ (var-get total-tokens-distributed) amount))
    (ok true)
  )
)

