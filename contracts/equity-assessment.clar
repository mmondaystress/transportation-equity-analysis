
(define-map assessments
  { assessment-id: uint }
  {
    creator: principal,
    location: (string-ascii 64),
    demographic-score: uint,
    accessibility-score: uint,
    community-impact-score: uint,
    mitigation-strategy: (string-ascii 256),
    created-at: uint,
    status: (string-ascii 16)
  }
)

(define-map assessment-counter
  { key: (string-ascii 20) }
  { count: uint }
)

(define-data-var assessment-fee uint u100)

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-OWNER (err u1001))
(define-constant ERR-INVALID-SCORE (err u1002))
(define-constant ERR-ASSESSMENT-NOT-FOUND (err u1003))
(define-constant ERR-INSUFFICIENT-FUNDS (err u1004))
(define-constant ERR-UNAUTHORIZED (err u1005))

(define-public (create-assessment (location (string-ascii 64)) (demographic-score uint) (accessibility-score uint) (community-impact-score uint) (mitigation-strategy (string-ascii 256)))
  (let (
    (assessment-id (+ (default-to u0 (get count (map-get? assessment-counter { key: "assessments" }))) u1))
    (score-valid (and (and (<= demographic-score u100) (<= accessibility-score u100)) (<= community-impact-score u100)))
  )
    (asserts! score-valid ERR-INVALID-SCORE)
    (map-set assessment-counter { key: "assessments" } { count: assessment-id })
    (map-set assessments 
      { assessment-id: assessment-id }
      {
        creator: tx-sender,
        location: location,
        demographic-score: demographic-score,
        accessibility-score: accessibility-score,
        community-impact-score: community-impact-score,
        mitigation-strategy: mitigation-strategy,
        created-at: burn-block-height,
        status: "active"
      }
    )
    (ok assessment-id)
  )
)

(define-public (update-assessment (assessment-id uint) (new-status (string-ascii 16)))
  (let (
    (assessment (map-get? assessments { assessment-id: assessment-id }))
  )
    (asserts! (is-some assessment) ERR-ASSESSMENT-NOT-FOUND)
    (asserts! (is-eq tx-sender (get creator (unwrap-panic assessment))) ERR-UNAUTHORIZED)
    (map-set assessments
      { assessment-id: assessment-id }
      (merge (unwrap-panic assessment) { status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? assessments { assessment-id: assessment-id })
)

(define-read-only (get-assessment-count)
  (default-to u0 (get count (map-get? assessment-counter { key: "assessments" })))
)

(define-public (set-assessment-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-OWNER)
    (var-set assessment-fee new-fee)
    (ok true)
  )
)

(define-read-only (get-assessment-fee)
  (var-get assessment-fee)
)

