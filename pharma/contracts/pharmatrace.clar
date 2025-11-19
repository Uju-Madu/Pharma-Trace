;; Pharma-Trace: Pharmaceutical Cold Chain Tracker
;; Tracks batch provenance and temperature compliance during transit

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_BATCH_NOT_FOUND (err u101))
(define-constant ERR_INVALID_HANDLER (err u102))
(define-constant ERR_INVALID_TEXT (err u103))
(define-constant ERR_TEMP_VIOLATION (err u104))
(define-constant ERR_ALREADY_LOGGED (err u105))

;; State Variables
(define-data-var next-batch-id uint u1)
(define-data-var tracking-active bool true)
(define-data-var max-temp-threshold uint u25) ;; Celsius
(define-data-var batch-validity-window uint u52560) ;; ~1 year blocks

;; Data Maps
(define-map batch-registry
  { batch-id: uint }
  {
    product-hash: (buff 32),
    drug-name: (string-ascii 100),
    manufacturer: principal,
    status: (string-ascii 70),
    manuf-date: uint,
    last-scan: uint,
    scan-count: uint,
    quality-rating: uint
  }
)

(define-map transit-logs
  { batch-id: uint, log-id: uint }
  {
    location: (string-ascii 70),
    handler: principal,
    notes: (string-ascii 120),
    timestamp: uint,
    temp-reading: uint,
    is-compliant: bool,
    scanner-sig: (buff 32)
  }
)

(define-map authorized-handlers
  { handler: principal }
  {
    name: (string-ascii 120),
    role: (string-ascii 70),
    security-level: uint,
    active: bool,
    batches-handled: uint
  }
)

;; Validation
(define-private (validate-str-len (str (string-ascii 120)) (max uint))
  (and (> (len str) u0) (<= (len str) max))
)

(define-private (is-authorized-handler (handler principal))
  (match (map-get? authorized-handlers { handler: handler })
    data (get active data)
    false
  )
)

;; Administrative Functions
(define-public (register-handler 
  (handler principal) 
  (name (string-ascii 120)) 
  (role (string-ascii 70))
  (level uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (validate-str-len name u120) ERR_INVALID_TEXT)
    (asserts! (is-eq handler handler) ERR_INVALID_HANDLER)
    (asserts! (validate-str-len role u70) ERR_INVALID_TEXT)
    (asserts! (<= level u10) ERR_INVALID_TEXT)
    (ok (map-set authorized-handlers
      { handler: handler }
      { 
        name: name, 
        role: role, 
        security-level: level, 
        active: true, 
        batches-handled: u0 
      }
    ))
  )
)

;; Core Logic
(define-public (initialize-batch 
  (product-hash (buff 32))
  (drug-name (string-ascii 100))
  (initial-quality uint))
  (let ((batch-id (var-get next-batch-id)))
    (asserts! (var-get tracking-active) ERR_NOT_AUTHORIZED)
    (asserts! (is-authorized-handler tx-sender) ERR_INVALID_HANDLER)
    (asserts! (validate-str-len drug-name u100) ERR_INVALID_TEXT)
    (asserts! (is-eq (len product-hash) u32) ERR_INVALID_TEXT)
    (asserts! (<= initial-quality u100) ERR_INVALID_TEXT)
    
    (map-set batch-registry
      { batch-id: batch-id }
      {
        product-hash: product-hash,
        drug-name: drug-name,
        manufacturer: tx-sender,
        status: "manufactured",
        manuf-date: stacks-block-height,
        last-scan: stacks-block-height,
        scan-count: u0,
        quality-rating: initial-quality
      }
    )
    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

(define-public (log-transit-event 
  (batch-id uint) 
  (location (string-ascii 70)) 
  (notes (string-ascii 120)) 
  (temp-reading uint)
  (scanner-sig (buff 32)))
  (let ((batch (unwrap! (map-get? batch-registry { batch-id: batch-id }) ERR_BATCH_NOT_FOUND))
        (log-id (+ (get scan-count batch) u1)))
    
    (asserts! (var-get tracking-active) ERR_NOT_AUTHORIZED)
    (asserts! (is-authorized-handler tx-sender) ERR_INVALID_HANDLER)
    (asserts! (> batch-id u0) ERR_BATCH_NOT_FOUND)
    (asserts! (validate-str-len location u70) ERR_INVALID_TEXT)
    (asserts! (validate-str-len notes u120) ERR_INVALID_TEXT)
    (asserts! (<= temp-reading u200) ERR_INVALID_TEXT)
    (asserts! (is-eq (len scanner-sig) u32) ERR_INVALID_TEXT)
    
    (map-set transit-logs
      { batch-id: batch-id, log-id: log-id }
      {
        location: location,
        handler: tx-sender,
        notes: notes,
        timestamp: stacks-block-height,
        temp-reading: temp-reading,
        is-compliant: (<= temp-reading (var-get max-temp-threshold)),
        scanner-sig: scanner-sig
      }
    )
    
    (map-set batch-registry
      { batch-id: batch-id }
      (merge batch { 
        status: location,
        last-scan: stacks-block-height,
        scan-count: log-id
      })
    )
    (ok log-id)
  )
)

;; Read Only
(define-read-only (get-batch-details (batch-id uint))
  (map-get? batch-registry { batch-id: batch-id })
)

(define-read-only (verify-chain-compliance (batch-id uint))
  (match (map-get? batch-registry { batch-id: batch-id })
    batch (< (- stacks-block-height (get manuf-date batch)) (var-get batch-validity-window))
    false
  )
)