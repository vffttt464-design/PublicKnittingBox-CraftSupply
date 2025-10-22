;; Pattern & Project Library Contract
;; Share free patterns, track community projects, and coordinate skill-sharing workshops

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-already-rated (err u104))

;; Data Variables
(define-data-var pattern-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var workshop-nonce uint u0)

;; Data Maps
(define-map patterns
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    skill-level: (string-ascii 20),
    craft-type: (string-ascii 30),
    yarn-weight: (string-ascii 30),
    estimated-time: uint,
    pattern-url: (string-ascii 200),
    rating-sum: uint,
    rating-count: uint,
    downloads: uint,
    created-at: uint
  }
)

(define-map projects
  uint
  {
    crafter: principal,
    pattern-id: uint,
    project-name: (string-ascii 100),
    status: (string-ascii 20),
    progress-percentage: uint,
    started-at: uint,
    completed-at: uint,
    notes: (string-ascii 300),
    shared-publicly: bool
  }
)

(define-map workshops
  uint
  {
    organizer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    skill-level: (string-ascii 20),
    max-participants: uint,
    current-participants: uint,
    station-id: uint,
    scheduled-at: uint,
    duration-hours: uint,
    is-active: bool
  }
)

(define-map pattern-ratings
  { pattern-id: uint, rater: principal }
  {
    rating: uint,
    review: (string-ascii 300),
    rated-at: uint
  }
)

(define-map workshop-participants
  { workshop-id: uint, participant: principal }
  {
    registered-at: uint,
    attended: bool,
    feedback: (string-ascii 300)
  }
)

(define-map pattern-tags
  { pattern-id: uint, tag: (string-ascii 30) }
  bool
)

;; Read-only functions
(define-read-only (get-pattern (pattern-id uint))
  (map-get? patterns pattern-id)
)

(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

(define-read-only (get-workshop (workshop-id uint))
  (map-get? workshops workshop-id)
)

(define-read-only (get-pattern-rating (pattern-id uint) (rater principal))
  (map-get? pattern-ratings { pattern-id: pattern-id, rater: rater })
)

(define-read-only (get-workshop-participant (workshop-id uint) (participant principal))
  (map-get? workshop-participants { workshop-id: workshop-id, participant: participant })
)

(define-read-only (has-pattern-tag (pattern-id uint) (tag (string-ascii 30)))
  (default-to false (map-get? pattern-tags { pattern-id: pattern-id, tag: tag }))
)

(define-read-only (get-pattern-nonce)
  (ok (var-get pattern-nonce))
)

(define-read-only (get-project-nonce)
  (ok (var-get project-nonce))
)

(define-read-only (get-workshop-nonce)
  (ok (var-get workshop-nonce))
)

(define-read-only (get-pattern-average-rating (pattern-id uint))
  (match (map-get? patterns pattern-id)
    pattern
      (if (> (get rating-count pattern) u0)
        (ok (/ (get rating-sum pattern) (get rating-count pattern)))
        (ok u0)
      )
    err-not-found
  )
)

;; Public functions
(define-public (share-pattern
  (title (string-ascii 100))
  (description (string-ascii 500))
  (skill-level (string-ascii 20))
  (craft-type (string-ascii 30))
  (yarn-weight (string-ascii 30))
  (estimated-time uint)
  (pattern-url (string-ascii 200))
)
  (let
    (
      (pattern-id (var-get pattern-nonce))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (map-set patterns
      pattern-id
      {
        creator: tx-sender,
        title: title,
        description: description,
        skill-level: skill-level,
        craft-type: craft-type,
        yarn-weight: yarn-weight,
        estimated-time: estimated-time,
        pattern-url: pattern-url,
        rating-sum: u0,
        rating-count: u0,
        downloads: u0,
        created-at: stacks-block-height
      }
    )
    (var-set pattern-nonce (+ pattern-id u1))
    (ok pattern-id)
  )
)

(define-public (start-project
  (pattern-id uint)
  (project-name (string-ascii 100))
  (notes (string-ascii 300))
)
  (let
    (
      (project-id (var-get project-nonce))
    )
    (asserts! (is-some (map-get? patterns pattern-id)) err-not-found)
    (asserts! (> (len project-name) u0) err-invalid-input)
    (map-set projects
      project-id
      {
        crafter: tx-sender,
        pattern-id: pattern-id,
        project-name: project-name,
        status: "in-progress",
        progress-percentage: u0,
        started-at: stacks-block-height,
        completed-at: u0,
        notes: notes,
        shared-publicly: false
      }
    )
    (var-set project-nonce (+ project-id u1))
    (ok project-id)
  )
)

(define-public (update-project-progress (project-id uint) (progress uint) (new-notes (string-ascii 300)))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get crafter project)) err-unauthorized)
    (asserts! (<= progress u100) err-invalid-input)
    (map-set projects
      project-id
      (merge project { 
        progress-percentage: progress,
        notes: new-notes,
        status: (if (is-eq progress u100) "completed" "in-progress"),
        completed-at: (if (is-eq progress u100) stacks-block-height (get completed-at project))
      })
    )
    (ok true)
  )
)

(define-public (rate-pattern (pattern-id uint) (rating uint) (review (string-ascii 300)))
  (let
    (
      (pattern (unwrap! (map-get? patterns pattern-id) err-not-found))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-input)
    (asserts! (is-none (map-get? pattern-ratings { pattern-id: pattern-id, rater: tx-sender })) err-already-rated)
    (map-set pattern-ratings
      { pattern-id: pattern-id, rater: tx-sender }
      {
        rating: rating,
        review: review,
        rated-at: stacks-block-height
      }
    )
    (map-set patterns
      pattern-id
      (merge pattern {
        rating-sum: (+ (get rating-sum pattern) rating),
        rating-count: (+ (get rating-count pattern) u1)
      })
    )
    (ok true)
  )
)

(define-public (schedule-workshop
  (title (string-ascii 100))
  (description (string-ascii 500))
  (skill-level (string-ascii 20))
  (max-participants uint)
  (station-id uint)
  (scheduled-at uint)
  (duration-hours uint)
)
  (let
    (
      (workshop-id (var-get workshop-nonce))
    )
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> max-participants u0) err-invalid-input)
    (asserts! (> duration-hours u0) err-invalid-input)
    (map-set workshops
      workshop-id
      {
        organizer: tx-sender,
        title: title,
        description: description,
        skill-level: skill-level,
        max-participants: max-participants,
        current-participants: u0,
        station-id: station-id,
        scheduled-at: scheduled-at,
        duration-hours: duration-hours,
        is-active: true
      }
    )
    (var-set workshop-nonce (+ workshop-id u1))
    (ok workshop-id)
  )
)

(define-public (register-for-workshop (workshop-id uint))
  (let
    (
      (workshop (unwrap! (map-get? workshops workshop-id) err-not-found))
    )
    (asserts! (get is-active workshop) err-invalid-input)
    (asserts! (< (get current-participants workshop) (get max-participants workshop)) err-invalid-input)
    (asserts! (is-none (map-get? workshop-participants { workshop-id: workshop-id, participant: tx-sender })) err-invalid-input)
    (map-set workshop-participants
      { workshop-id: workshop-id, participant: tx-sender }
      {
        registered-at: stacks-block-height,
        attended: false,
        feedback: ""
      }
    )
    (map-set workshops
      workshop-id
      (merge workshop { current-participants: (+ (get current-participants workshop) u1) })
    )
    (ok true)
  )
)

(define-public (mark-workshop-attended (workshop-id uint) (participant principal))
  (let
    (
      (workshop (unwrap! (map-get? workshops workshop-id) err-not-found))
      (participant-info (unwrap! (map-get? workshop-participants { workshop-id: workshop-id, participant: participant }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get organizer workshop)) err-unauthorized)
    (map-set workshop-participants
      { workshop-id: workshop-id, participant: participant }
      (merge participant-info { attended: true })
    )
    (ok true)
  )
)

(define-public (add-pattern-tag (pattern-id uint) (tag (string-ascii 30)))
  (begin
    (asserts! (is-some (map-get? patterns pattern-id)) err-not-found)
    (map-set pattern-tags { pattern-id: pattern-id, tag: tag } true)
    (ok true)
  )
)

(define-public (increment-pattern-downloads (pattern-id uint))
  (let
    (
      (pattern (unwrap! (map-get? patterns pattern-id) err-not-found))
    )
    (map-set patterns
      pattern-id
      (merge pattern { downloads: (+ (get downloads pattern) u1) })
    )
    (ok true)
  )
)

;; title: pattern-project-library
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

