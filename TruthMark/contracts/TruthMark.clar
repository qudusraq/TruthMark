;; TruthMark - Content Integrity Witness on Stacks
;; A smart contract for witnessing and attesting content authenticity and integrity

;; Constants
(define-constant WITNESS_AUTHORITY tx-sender)
(define-constant ERR_PERMISSION_DENIED (err u500))
(define-constant ERR_ATTESTATION_EXISTS (err u501))
(define-constant ERR_ATTESTATION_MISSING (err u502))
(define-constant ERR_SIGNATURE_INVALID (err u503))
(define-constant ERR_PRICE_INVALID (err u504))
(define-constant ERR_PAYMENT_FAILED (err u505))

;; Data Variables
(define-data-var attestation-price uint u500000) ;; 0.5 STX in microSTX
(define-data-var total-attestations uint u0)
(define-data-var witness-active bool true)

;; Data Maps
(define-map content-attestations 
  { content-signature: (buff 32) }
  {
    witness: principal,
    witnessed-at: uint,
    chain-position: uint,
    integrity-note: (string-ascii 256),
    price-paid: uint
  }
)

(define-map witness-attestation-ledger
  { witness: principal }
  { tally: uint }
)

(define-map content-guardian
  { content-signature: (buff 32) }
  { guardian: principal }
)

;; Public Functions

;; Witness content integrity
(define-public (witness-content (content-signature (buff 32)) (integrity-note (string-ascii 256)))
  (let
    (
      (price-now (var-get attestation-price))
      (position-now block-height)
      (moment-now (unwrap! (get-block-info? time position-now) ERR_SIGNATURE_INVALID))
    )
    (asserts! (var-get witness-active) ERR_PERMISSION_DENIED)
    (asserts! (> (len content-signature) u0) ERR_SIGNATURE_INVALID)
    (asserts! (is-none (map-get? content-attestations { content-signature: content-signature })) ERR_ATTESTATION_EXISTS)
    
    ;; Process payment
    (try! (stx-transfer? price-now tx-sender (as-contract tx-sender)))
    
    ;; Record attestation
    (map-set content-attestations
      { content-signature: content-signature }
      {
        witness: tx-sender,
        witnessed-at: moment-now,
        chain-position: position-now,
        integrity-note: integrity-note,
        price-paid: price-now
      }
    )
    
    ;; Assign guardian
    (map-set content-guardian
      { content-signature: content-signature }
      { guardian: tx-sender }
    )
    
    ;; Update witness ledger
    (map-set witness-attestation-ledger
      { witness: tx-sender }
      { tally: (+ (retrieve-witness-tally tx-sender) u1) }
    )
    
    ;; Increment counter
    (var-set total-attestations (+ (var-get total-attestations) u1))
    
    (ok { 
      content-signature: content-signature,
      witness: tx-sender,
      witnessed-at: moment-now,
      chain-position: position-now
    })
  )
)

;; Inspect content attestation
(define-public (inspect-attestation (content-signature (buff 32)))
  (match (map-get? content-attestations { content-signature: content-signature })
    attestation-record (ok attestation-record)
    ERR_ATTESTATION_MISSING
  )
)

;; Revise integrity note
(define-public (revise-note (content-signature (buff 32)) (new-note (string-ascii 256)))
  (let
    (
      (current-attestation (unwrap! (map-get? content-attestations { content-signature: content-signature }) ERR_ATTESTATION_MISSING))
      (guardian-record (unwrap! (map-get? content-guardian { content-signature: content-signature }) ERR_ATTESTATION_MISSING))
    )
    (asserts! (is-eq tx-sender (get guardian guardian-record)) ERR_PERMISSION_DENIED)
    
    (map-set content-attestations
      { content-signature: content-signature }
      (merge current-attestation { integrity-note: new-note })
    )
    
    (ok true)
  )
)

;; Multi-witness operation
(define-public (multi-witness (content-signatures (list 10 (buff 32))) (integrity-notes (list 10 (string-ascii 256))))
  (let
    (
      (combined-price (* (var-get attestation-price) (len content-signatures)))
    )
    (asserts! (var-get witness-active) ERR_PERMISSION_DENIED)
    (asserts! (is-eq (len content-signatures) (len integrity-notes)) ERR_SIGNATURE_INVALID)
    
    ;; Collect combined payment
    (try! (stx-transfer? combined-price tx-sender (as-contract tx-sender)))
    
    ;; Process all attestations
    (ok (map perform-attestation content-signatures integrity-notes))
  )
)

;; Admin Functions

;; Adjust attestation price
(define-public (adjust-price (updated-price uint))
  (begin
    (asserts! (is-eq tx-sender WITNESS_AUTHORITY) ERR_PERMISSION_DENIED)
    (asserts! (> updated-price u0) ERR_PRICE_INVALID)
    (var-set attestation-price updated-price)
    (ok updated-price)
  )
)

;; Control witness system
(define-public (control-witness (active bool))
  (begin
    (asserts! (is-eq tx-sender WITNESS_AUTHORITY) ERR_PERMISSION_DENIED)
    (var-set witness-active active)
    (ok active)
  )
)

;; Claim accumulated funds
(define-public (claim-funds (quantity uint) (destination principal))
  (begin
    (asserts! (is-eq tx-sender WITNESS_AUTHORITY) ERR_PERMISSION_DENIED)
    (try! (as-contract (stx-transfer? quantity tx-sender destination)))
    (ok quantity)
  )
)

;; Read-only Functions

;; Retrieve attestation data
(define-read-only (retrieve-attestation (content-signature (buff 32)))
  (map-get? content-attestations { content-signature: content-signature })
)

;; Retrieve guardian
(define-read-only (retrieve-guardian (content-signature (buff 32)))
  (map-get? content-guardian { content-signature: content-signature })
)

;; Check attestation existence
(define-read-only (attestation-exists (content-signature (buff 32)))
  (is-some (map-get? content-attestations { content-signature: content-signature }))
)

;; Retrieve witness tally
(define-read-only (retrieve-witness-tally (witness principal))
  (default-to u0 (get tally (map-get? witness-attestation-ledger { witness: witness })))
)

;; Retrieve current price
(define-read-only (retrieve-attestation-price)
  (var-get attestation-price)
)

;; Retrieve total attestations
(define-read-only (retrieve-total-attestations)
  (var-get total-attestations)
)

;; Check witness status
(define-read-only (is-witness-active)
  (var-get witness-active)
)

;; Retrieve system status
(define-read-only (retrieve-system-status)
  {
    authority: WITNESS_AUTHORITY,
    total-attestations: (var-get total-attestations),
    attestation-price: (var-get attestation-price),
    active: (var-get witness-active)
  }
)

;; Private Functions

;; Helper for multi-witness
(define-private (perform-attestation (content-signature (buff 32)) (integrity-note (string-ascii 256)))
  (let
    (
      (position-now block-height)
      (moment-now (unwrap-panic (get-block-info? time position-now)))
    )
    (if (is-none (map-get? content-attestations { content-signature: content-signature }))
      (begin
        (map-set content-attestations
          { content-signature: content-signature }
          {
            witness: tx-sender,
            witnessed-at: moment-now,
            chain-position: position-now,
            integrity-note: integrity-note,
            price-paid: (var-get attestation-price)
          }
        )
        (map-set content-guardian
          { content-signature: content-signature }
          { guardian: tx-sender }
        )
        (map-set witness-attestation-ledger
          { witness: tx-sender }
          { tally: (+ (retrieve-witness-tally tx-sender) u1) }
        )
        (var-set total-attestations (+ (var-get total-attestations) u1))
        { witnessed: true, signature: content-signature }
      )
      { witnessed: false, signature: content-signature }
    )
  )
)

;; Validation Functions

;; Validate signature format
(define-read-only (validate-signature (content-signature (buff 32)))
  (and 
    (> (len content-signature) u0)
    (is-eq (len content-signature) u32)
  )
)

;; Retrieve witness metrics
(define-read-only (retrieve-witness-metrics (witness principal))
  {
    attestations-made: (retrieve-witness-tally witness),
    total-spent: (* (retrieve-witness-tally witness) (var-get attestation-price))
  }
)