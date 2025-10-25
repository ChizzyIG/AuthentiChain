;; AuthentiChain - Digital Certification and Tracking Smart Contract
;; A decentralized certificate verification system secured by Bitcoin through Stacks

;; Constants
(define-constant contract-authority tx-sender)
(define-constant err-authority-only (err u100))
(define-constant err-certificate-not-found (err u101))
(define-constant err-access-restricted (err u102))
(define-constant err-certificate-exists (err u103))
(define-constant err-invalid-state (err u104))

;; Data Variables
(define-data-var certificate-index uint u0)

;; Certificate State Options
(define-constant STATE-ISSUED u0)
(define-constant STATE-REVIEWED u1)
(define-constant STATE-TRANSFERRED u2)
(define-constant STATE-ATTESTED u3)

;; Data Maps
(define-map certificate-database
    { certificate-id: uint }
    {
        certificate-info: (string-ascii 100),
        issuer: principal,
        current-bearer: principal,
        state: uint,
        issued-at: uint,
        last-modified: uint,
        origin-site: (string-ascii 100),
        target-site: (string-ascii 100)
    }
)

(define-map activity-trail
    { certificate-id: uint, activity-id: uint }
    {
        validator: principal,
        state: uint,
        site: (string-ascii 100),
        logged-at: uint,
        annotation: (string-ascii 256)
    }
)

(define-map activity-index
    { certificate-id: uint }
    { total-activities: uint }
)

(define-map verified-delegates
    { delegate: principal, issuer: principal }
    { verified: bool }
)

;; Read-only functions
(define-read-only (get-certificate (certificate-id uint))
    (map-get? certificate-database { certificate-id: certificate-id })
)

(define-read-only (get-activity (certificate-id uint) (activity-id uint))
    (map-get? activity-trail { certificate-id: certificate-id, activity-id: activity-id })
)

(define-read-only (get-activity-count (certificate-id uint))
    (default-to { total-activities: u0 } (map-get? activity-index { certificate-id: certificate-id }))
)

(define-read-only (check-delegate-status (delegate principal) (issuer principal))
    (default-to false (get verified (map-get? verified-delegates { delegate: delegate, issuer: issuer })))
)

;; Private functions
(define-private (record-activity (certificate-id uint))
    (let
        (
            (current-activities (get total-activities (get-activity-count certificate-id)))
            (updated-activities (+ current-activities u1))
        )
        (map-set activity-index
            { certificate-id: certificate-id }
            { total-activities: updated-activities }
        )
        updated-activities
    )
)

;; Public functions
(define-public (issue-certificate (certificate-info (string-ascii 100)) (origin-site (string-ascii 100)) (target-site (string-ascii 100)))
    (let
        (
            (certificate-id (var-get certificate-index))
            (current-block stacks-block-height)
        )
        ;; Create certificate record
        (map-set certificate-database
            { certificate-id: certificate-id }
            {
                certificate-info: certificate-info,
                issuer: tx-sender,
                current-bearer: tx-sender,
                state: STATE-ISSUED,
                issued-at: current-block,
                last-modified: current-block,
                origin-site: origin-site,
                target-site: target-site
            }
        )
        ;; Initialize activity index
        (map-set activity-index
            { certificate-id: certificate-id }
            { total-activities: u0 }
        )
        ;; Record initial activity
        (map-set activity-trail
            { certificate-id: certificate-id, activity-id: u0 }
            {
                validator: tx-sender,
                state: STATE-ISSUED,
                site: origin-site,
                logged-at: current-block,
                annotation: "Certificate issued and recorded"
            }
        )
        ;; Record activity
        (record-activity certificate-id)
        ;; Increment certificate index
        (var-set certificate-index (+ certificate-id u1))
        (ok certificate-id)
    )
)

(define-public (update-certificate-state (certificate-id uint) (updated-state uint) (site (string-ascii 100)) (annotation (string-ascii 256)))
    (let
        (
            (cert-data (unwrap! (get-certificate certificate-id) err-certificate-not-found))
            (next-activity (get total-activities (get-activity-count certificate-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is current bearer or verified delegate
        (asserts! (or 
            (is-eq tx-sender (get current-bearer cert-data))
            (check-delegate-status tx-sender (get issuer cert-data))
        ) err-access-restricted)
        
        ;; Validate state
        (asserts! (<= updated-state STATE-ATTESTED) err-invalid-state)
        
        ;; Update certificate
        (map-set certificate-database
            { certificate-id: certificate-id }
            (merge cert-data {
                state: updated-state,
                last-modified: current-block
            })
        )
        
        ;; Add activity trail entry
        (map-set activity-trail
            { certificate-id: certificate-id, activity-id: next-activity }
            {
                validator: tx-sender,
                state: updated-state,
                site: site,
                logged-at: current-block,
                annotation: annotation
            }
        )
        
        ;; Record activity
        (record-activity certificate-id)
        (ok true)
    )
)

(define-public (transfer-certificate (certificate-id uint) (new-bearer principal) (site (string-ascii 100)) (annotation (string-ascii 256)))
    (let
        (
            (cert-data (unwrap! (get-certificate certificate-id) err-certificate-not-found))
            (next-activity (get total-activities (get-activity-count certificate-id)))
            (current-block stacks-block-height)
        )
        ;; Check if caller is current bearer or verified delegate
        (asserts! (or 
            (is-eq tx-sender (get current-bearer cert-data))
            (check-delegate-status tx-sender (get issuer cert-data))
        ) err-access-restricted)
        
        ;; Update certificate bearer
        (map-set certificate-database
            { certificate-id: certificate-id }
            (merge cert-data {
                current-bearer: new-bearer,
                last-modified: current-block,
                state: STATE-TRANSFERRED
            })
        )
        
        ;; Add activity trail entry
        (map-set activity-trail
            { certificate-id: certificate-id, activity-id: next-activity }
            {
                validator: new-bearer,
                state: STATE-TRANSFERRED,
                site: site,
                logged-at: current-block,
                annotation: annotation
            }
        )
        
        ;; Record activity
        (record-activity certificate-id)
        (ok true)
    )
)

(define-public (verify-delegate (delegate principal))
    (begin
        (map-set verified-delegates
            { delegate: delegate, issuer: tx-sender }
            { verified: true }
        )
        (ok true)
    )
)

(define-public (revoke-delegate (delegate principal))
    (begin
        (map-set verified-delegates
            { delegate: delegate, issuer: tx-sender }
            { verified: false }
        )
        (ok true)
    )
)