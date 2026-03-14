;; Academic Peer Review Ledger Smart Contract
;; A transparent, immutable ledger for tracking academic journal peer review processes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-reviewer (err u105))
(define-constant err-already-reviewed (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-manuscript-not-found (err u108))
(define-constant err-reviewer-not-found (err u109))
(define-constant err-invalid-decision (err u110))

;; Manuscript status types
(define-constant status-submitted u1)
(define-constant status-under-review u2)
(define-constant status-revisions-requested u3)
(define-constant status-accepted u4)
(define-constant status-rejected u5)
(define-constant status-published u6)

;; Review recommendation types
(define-constant recommendation-accept u1)
(define-constant recommendation-minor-revision u2)
(define-constant recommendation-major-revision u3)
(define-constant recommendation-reject u4)

;; Data Variables
(define-data-var manuscript-counter uint u0)
(define-data-var reviewer-counter uint u0)
(define-data-var review-counter uint u0)
(define-data-var decision-counter uint u0)
(define-data-var publication-counter uint u0)

;; Data Maps

;; Manuscripts: stores manuscript submission details
(define-map manuscripts
  { manuscript-id: uint }
  {
    title: (string-ascii 200),
    abstract-hash: (buff 32),
    keywords: (string-ascii 100),
    author: principal,
    co-authors: (list 10 principal),
    submission-date: uint,
    status: uint,
    version: uint,
    assigned-reviewers: (list 5 uint)
  }
)

;; Reviewers: stores reviewer credentials and information
(define-map reviewers
  { reviewer-id: uint }
  {
    reviewer-address: principal,
    name: (string-ascii 100),
    institution: (string-ascii 150),
    expertise-areas: (string-ascii 200),
    total-reviews-completed: uint,
    reputation-score: uint,
    active-assignments: uint,
    registration-date: uint
  }
)

;; Reviewer principal to ID mapping
(define-map reviewer-principal-to-id
  { reviewer-address: principal }
  { reviewer-id: uint }
)

;; Reviews: stores individual review submissions
(define-map reviews
  { review-id: uint }
  {
    manuscript-id: uint,
    reviewer-id: uint,
    submission-timestamp: uint,
    overall-rating: uint,
    methodology-rating: uint,
    originality-rating: uint,
    clarity-rating: uint,
    comments-hash: (buff 32),
    recommendation: uint,
    is-confidential: bool
  }
)

;; Manuscript reviews mapping
(define-map manuscript-reviews
  { manuscript-id: uint, reviewer-id: uint }
  { review-id: uint, completed: bool }
)

;; Editorial decisions: stores editorial decisions on manuscripts
(define-map editorial-decisions
  { decision-id: uint }
  {
    manuscript-id: uint,
    editor: principal,
    decision-type: uint,
    decision-date: uint,
    justification-hash: (buff 32),
    reviewer-count: uint,
    average-rating: uint
  }
)

;; Publications: stores published manuscript records
(define-map publications
  { publication-id: uint }
  {
    manuscript-id: uint,
    doi: (string-ascii 100),
    publication-date: uint,
    journal-name: (string-ascii 150),
    volume: uint,
    issue: uint,
    pages: (string-ascii 20),
    citation-count: uint
  }
)

;; Manuscript to publication mapping
(define-map manuscript-to-publication
  { manuscript-id: uint }
  { publication-id: uint }
)

;; Author manuscripts list
(define-map author-manuscripts
  { author: principal, index: uint }
  { manuscript-id: uint }
)

(define-map author-manuscript-count
  { author: principal }
  { count: uint }
)

;; Reviewer assignments tracking
(define-map reviewer-assignments
  { reviewer-id: uint, index: uint }
  { manuscript-id: uint, assigned-date: uint, completed: bool }
)

;; Read-only functions

(define-read-only (get-manuscript-details (manuscript-id uint))
  (ok (map-get? manuscripts { manuscript-id: manuscript-id }))
)

(define-read-only (get-reviewer-info (reviewer-id uint))
  (ok (map-get? reviewers { reviewer-id: reviewer-id }))
)

(define-read-only (get-reviewer-by-principal (reviewer-address principal))
  (match (map-get? reviewer-principal-to-id { reviewer-address: reviewer-address })
    entry (ok (map-get? reviewers { reviewer-id: (get reviewer-id entry) }))
    err-not-found
  )
)

(define-read-only (get-review-details (review-id uint))
  (ok (map-get? reviews { review-id: review-id }))
)

(define-read-only (get-editorial-decision (decision-id uint))
  (ok (map-get? editorial-decisions { decision-id: decision-id }))
)

(define-read-only (get-publication-details (publication-id uint))
  (ok (map-get? publications { publication-id: publication-id }))
)

(define-read-only (get-manuscript-count)
  (ok (var-get manuscript-counter))
)

(define-read-only (get-reviewer-count)
  (ok (var-get reviewer-counter))
)

(define-read-only (get-review-count)
  (ok (var-get review-counter))
)

(define-read-only (get-author-manuscript-count (author principal))
  (ok (default-to u0 (get count (map-get? author-manuscript-count { author: author }))))
)

(define-read-only (get-author-manuscript-at-index (author principal) (index uint))
  (ok (map-get? author-manuscripts { author: author, index: index }))
)

(define-read-only (get-manuscript-review-status (manuscript-id uint) (reviewer-id uint))
  (ok (map-get? manuscript-reviews { manuscript-id: manuscript-id, reviewer-id: reviewer-id }))
)

(define-read-only (get-reviewer-assignment (reviewer-id uint) (index uint))
  (ok (map-get? reviewer-assignments { reviewer-id: reviewer-id, index: index }))
)

;; Public functions

;; Submit a new manuscript
(define-public (submit-manuscript 
  (title (string-ascii 200))
  (abstract-hash (buff 32))
  (keywords (string-ascii 100))
  (co-authors (list 10 principal)))
  (let
    (
      (new-manuscript-id (+ (var-get manuscript-counter) u1))
      (author-count (default-to u0 (get count (map-get? author-manuscript-count { author: tx-sender }))))
    )
    (map-set manuscripts
      { manuscript-id: new-manuscript-id }
      {
        title: title,
        abstract-hash: abstract-hash,
        keywords: keywords,
        author: tx-sender,
        co-authors: co-authors,
        submission-date: stacks-block-height,
        status: status-submitted,
        version: u1,
        assigned-reviewers: (list)
      }
    )
    (map-set author-manuscripts
      { author: tx-sender, index: author-count }
      { manuscript-id: new-manuscript-id }
    )
    (map-set author-manuscript-count
      { author: tx-sender }
      { count: (+ author-count u1) }
    )
    (var-set manuscript-counter new-manuscript-id)
    (ok new-manuscript-id)
  )
)

;; Register a new reviewer
(define-public (register-reviewer
  (name (string-ascii 100))
  (institution (string-ascii 150))
  (expertise-areas (string-ascii 200)))
  (let
    (
      (new-reviewer-id (+ (var-get reviewer-counter) u1))
    )
    (asserts! (is-none (map-get? reviewer-principal-to-id { reviewer-address: tx-sender })) err-already-exists)
    (map-set reviewers
      { reviewer-id: new-reviewer-id }
      {
        reviewer-address: tx-sender,
        name: name,
        institution: institution,
        expertise-areas: expertise-areas,
        total-reviews-completed: u0,
        reputation-score: u100,
        active-assignments: u0,
        registration-date: stacks-block-height
      }
    )
    (map-set reviewer-principal-to-id
      { reviewer-address: tx-sender }
      { reviewer-id: new-reviewer-id }
    )
    (var-set reviewer-counter new-reviewer-id)
    (ok new-reviewer-id)
  )
)

;; Assign a reviewer to a manuscript
(define-public (assign-reviewer-to-manuscript (manuscript-id uint) (reviewer-id uint))
  (let
    (
      (manuscript (unwrap! (map-get? manuscripts { manuscript-id: manuscript-id }) err-manuscript-not-found))
      (reviewer (unwrap! (map-get? reviewers { reviewer-id: reviewer-id }) err-reviewer-not-found))
      (current-reviewers (get assigned-reviewers manuscript))
      (reviewer-assignments-count (get active-assignments reviewer))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< (len current-reviewers) u5) err-invalid-status)
    (map-set manuscripts
      { manuscript-id: manuscript-id }
      (merge manuscript { 
        assigned-reviewers: (unwrap-panic (as-max-len? (append current-reviewers reviewer-id) u5)),
        status: status-under-review 
      })
    )
    (map-set reviewers
      { reviewer-id: reviewer-id }
      (merge reviewer { active-assignments: (+ reviewer-assignments-count u1) })
    )
    (map-set reviewer-assignments
      { reviewer-id: reviewer-id, index: reviewer-assignments-count }
      { manuscript-id: manuscript-id, assigned-date: stacks-block-height, completed: false }
    )
    (map-set manuscript-reviews
      { manuscript-id: manuscript-id, reviewer-id: reviewer-id }
      { review-id: u0, completed: false }
    )
    (ok true)
  )
)

;; Submit a review for a manuscript
(define-public (submit-review
  (manuscript-id uint)
  (overall-rating uint)
  (methodology-rating uint)
  (originality-rating uint)
  (clarity-rating uint)
  (comments-hash (buff 32))
  (recommendation uint))
  (let
    (
      (reviewer-mapping (unwrap! (map-get? reviewer-principal-to-id { reviewer-address: tx-sender }) err-unauthorized))
      (reviewer-id (get reviewer-id reviewer-mapping))
      (reviewer (unwrap! (map-get? reviewers { reviewer-id: reviewer-id }) err-reviewer-not-found))
      (manuscript (unwrap! (map-get? manuscripts { manuscript-id: manuscript-id }) err-manuscript-not-found))
      (review-status (unwrap! (map-get? manuscript-reviews { manuscript-id: manuscript-id, reviewer-id: reviewer-id }) err-unauthorized))
      (new-review-id (+ (var-get review-counter) u1))
    )
    (asserts! (not (get completed review-status)) err-already-reviewed)
    (asserts! (and (<= overall-rating u10) (>= overall-rating u1)) err-invalid-rating)
    (asserts! (and (<= methodology-rating u10) (>= methodology-rating u1)) err-invalid-rating)
    (asserts! (and (<= originality-rating u10) (>= originality-rating u1)) err-invalid-rating)
    (asserts! (and (<= clarity-rating u10) (>= clarity-rating u1)) err-invalid-rating)
    (asserts! (and (<= recommendation u4) (>= recommendation u1)) err-invalid-decision)
    (map-set reviews
      { review-id: new-review-id }
      {
        manuscript-id: manuscript-id,
        reviewer-id: reviewer-id,
        submission-timestamp: stacks-block-height,
        overall-rating: overall-rating,
        methodology-rating: methodology-rating,
        originality-rating: originality-rating,
        clarity-rating: clarity-rating,
        comments-hash: comments-hash,
        recommendation: recommendation,
        is-confidential: true
      }
    )
    (map-set manuscript-reviews
      { manuscript-id: manuscript-id, reviewer-id: reviewer-id }
      { review-id: new-review-id, completed: true }
    )
    (map-set reviewers
      { reviewer-id: reviewer-id }
      (merge reviewer { 
        total-reviews-completed: (+ (get total-reviews-completed reviewer) u1),
        active-assignments: (- (get active-assignments reviewer) u1)
      })
    )
    (var-set review-counter new-review-id)
    (ok new-review-id)
  )
)

;; Record an editorial decision
(define-public (record-editorial-decision
  (manuscript-id uint)
  (decision-type uint)
  (justification-hash (buff 32))
  (reviewer-count uint)
  (average-rating uint))
  (let
    (
      (manuscript (unwrap! (map-get? manuscripts { manuscript-id: manuscript-id }) err-manuscript-not-found))
      (new-decision-id (+ (var-get decision-counter) u1))
      (new-status (if (is-eq decision-type recommendation-accept)
                    status-accepted
                    (if (is-eq decision-type recommendation-reject)
                      status-rejected
                      status-revisions-requested)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (<= decision-type u4) (>= decision-type u1)) err-invalid-decision)
    (map-set editorial-decisions
      { decision-id: new-decision-id }
      {
        manuscript-id: manuscript-id,
        editor: tx-sender,
        decision-type: decision-type,
        decision-date: stacks-block-height,
        justification-hash: justification-hash,
        reviewer-count: reviewer-count,
        average-rating: average-rating
      }
    )
    (map-set manuscripts
      { manuscript-id: manuscript-id }
      (merge manuscript { status: new-status })
    )
    (var-set decision-counter new-decision-id)
    (ok new-decision-id)
  )
)

;; Register a publication
(define-public (register-publication
  (manuscript-id uint)
  (doi (string-ascii 100))
  (journal-name (string-ascii 150))
  (volume uint)
  (issue uint)
  (pages (string-ascii 20)))
  (let
    (
      (manuscript (unwrap! (map-get? manuscripts { manuscript-id: manuscript-id }) err-manuscript-not-found))
      (new-publication-id (+ (var-get publication-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status manuscript) status-accepted) err-invalid-status)
    (map-set publications
      { publication-id: new-publication-id }
      {
        manuscript-id: manuscript-id,
        doi: doi,
        publication-date: stacks-block-height,
        journal-name: journal-name,
        volume: volume,
        issue: issue,
        pages: pages,
        citation-count: u0
      }
    )
    (map-set manuscript-to-publication
      { manuscript-id: manuscript-id }
      { publication-id: new-publication-id }
    )
    (map-set manuscripts
      { manuscript-id: manuscript-id }
      (merge manuscript { status: status-published })
    )
    (var-set publication-counter new-publication-id)
    (ok new-publication-id)
  )
)

;; Update manuscript status
(define-public (update-manuscript-status (manuscript-id uint) (new-status uint))
  (let
    (
      (manuscript (unwrap! (map-get? manuscripts { manuscript-id: manuscript-id }) err-manuscript-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (<= new-status u6) (>= new-status u1)) err-invalid-status)
    (map-set manuscripts
      { manuscript-id: manuscript-id }
      (merge manuscript { status: new-status })
    )
    (ok true)
  )
)

;; Update reviewer reputation score
(define-public (update-reviewer-reputation (reviewer-id uint) (new-reputation uint))
  (let
    (
      (reviewer (unwrap! (map-get? reviewers { reviewer-id: reviewer-id }) err-reviewer-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set reviewers
      { reviewer-id: reviewer-id }
      (merge reviewer { reputation-score: new-reputation })
    )
    (ok true)
  )
)

;; Update publication citation count
(define-public (update-citation-count (publication-id uint) (new-count uint))
  (let
    (
      (publication (unwrap! (map-get? publications { publication-id: publication-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set publications
      { publication-id: publication-id }
      (merge publication { citation-count: new-count })
    )
    (ok true)
  )
)

;; Get manuscript publication
(define-read-only (get-manuscript-publication (manuscript-id uint))
  (match (map-get? manuscript-to-publication { manuscript-id: manuscript-id })
    entry (ok (map-get? publications { publication-id: (get publication-id entry) }))
    err-not-found
  )
)

;; Calculate average rating for a manuscript
(define-read-only (calculate-manuscript-average-rating (manuscript-id uint) (review-ids (list 5 uint)))
  (ok (fold calculate-rating-sum review-ids u0))
)

(define-private (calculate-rating-sum (review-id uint) (sum uint))
  (match (map-get? reviews { review-id: review-id })
    review (+ sum (get overall-rating review))
    sum
  )
)

;; Helper function to check if reviewer is assigned to manuscript
(define-read-only (is-reviewer-assigned (manuscript-id uint) (reviewer-id uint))
  (match (map-get? manuscript-reviews { manuscript-id: manuscript-id, reviewer-id: reviewer-id })
    entry (ok true)
    (ok false)
  )
)

;; title: peer-review-ledger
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

