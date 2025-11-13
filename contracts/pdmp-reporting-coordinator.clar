;; title: pdmp-reporting-coordinator
;; version: 1.0.0
;; summary: Prescription Drug Monitoring Program reporting and query system
;; description: Submit dispensing data, query patient histories, identify risks, 
;; support clinical decisions, and prevent prescription abuse

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_DATA (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_INVALID_PROVIDER (err u104))
(define-constant ERR_INVALID_PATIENT (err u105))

;; DEA Schedule Classifications
(define-constant SCHEDULE_II u2)
(define-constant SCHEDULE_III u3)
(define-constant SCHEDULE_IV u4)
(define-constant SCHEDULE_V u5)

;; Risk thresholds
(define-constant HIGH_RISK_THRESHOLD u75)
(define-constant MEDIUM_RISK_THRESHOLD u50)
(define-constant MAX_MME_DAILY u90)

;; Data Variables
(define-data-var report-counter uint u0)
(define-data-var query-counter uint u0)
(define-data-var total-prescriptions uint u0)
(define-data-var flagged-patients uint u0)

;; Data Maps

;; Dispensing Reports - Main prescription data storage
(define-map dispensing-reports
  { report-id: uint }
  {
    pharmacy-id: principal,
    patient-id: (string-ascii 64),
    prescriber-dea: (string-ascii 20),
    prescriber-npi: (string-ascii 20),
    drug-ndc: (string-ascii 20),
    drug-name: (string-ascii 100),
    drug-strength: (string-ascii 20),
    quantity: uint,
    days-supply: uint,
    fill-date: uint,
    refills-remaining: uint,
    dea-schedule: uint,
    mme-value: uint,
    submission-timestamp: uint
  }
)

;; Patient History Index - Quick lookup by patient
(define-map patient-prescriptions
  { patient-id: (string-ascii 64), prescription-index: uint }
  { report-id: uint }
)

;; Patient Prescription Counters
(define-map patient-rx-count
  { patient-id: (string-ascii 64) }
  { count: uint, last-updated: uint }
)

;; Provider Authorization - Who can access PDMP data
(define-map authorized-providers
  { provider-id: principal }
  {
    dea-number: (string-ascii 20),
    npi-number: (string-ascii 20),
    provider-type: (string-ascii 50),
    authorized: bool,
    authorization-date: uint
  }
)

;; Pharmacy Registration
(define-map registered-pharmacies
  { pharmacy-id: principal }
  {
    pharmacy-name: (string-ascii 100),
    license-number: (string-ascii 30),
    registered: bool,
    registration-date: uint
  }
)

;; Risk Flags - Patient concerns and alerts
(define-map risk-flags
  { patient-id: (string-ascii 64) }
  {
    risk-score: uint,
    multiple-prescribers: bool,
    multiple-pharmacies: bool,
    overlapping-rx: bool,
    high-mme: bool,
    early-refills: uint,
    last-assessment: uint
  }
)

;; Query Audit Log
(define-map query-logs
  { query-id: uint }
  {
    querying-provider: principal,
    patient-id: (string-ascii 64),
    query-timestamp: uint,
    query-reason: (string-ascii 200)
  }
)

;; Public Functions

;; Register a pharmacy to submit dispensing data
(define-public (register-pharmacy (pharmacy-name (string-ascii 100)) (license-number (string-ascii 30)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set registered-pharmacies
      { pharmacy-id: tx-sender }
      {
        pharmacy-name: pharmacy-name,
        license-number: license-number,
        registered: true,
        registration-date: block-height
      }
    ))
  )
)

;; Authorize a healthcare provider to query PDMP
(define-public (authorize-provider 
    (provider-id principal)
    (dea-number (string-ascii 20))
    (npi-number (string-ascii 20))
    (provider-type (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (ok (map-set authorized-providers
      { provider-id: provider-id }
      {
        dea-number: dea-number,
        npi-number: npi-number,
        provider-type: provider-type,
        authorized: true,
        authorization-date: block-height
      }
    ))
  )
)

;; Submit a controlled substance dispensing report
(define-public (submit-dispensing
    (patient-id (string-ascii 64))
    (prescriber-dea (string-ascii 20))
    (prescriber-npi (string-ascii 20))
    (drug-ndc (string-ascii 20))
    (drug-name (string-ascii 100))
    (drug-strength (string-ascii 20))
    (quantity uint)
    (days-supply uint)
    (refills-remaining uint)
    (dea-schedule uint)
    (mme-value uint))
  (let
    (
      (new-report-id (+ (var-get report-counter) u1))
      (patient-count (default-to { count: u0, last-updated: u0 } 
        (map-get? patient-rx-count { patient-id: patient-id })))
      (new-patient-count (+ (get count patient-count) u1))
    )
    ;; Verify pharmacy is registered
    (asserts! (is-pharmacy-registered tx-sender) ERR_UNAUTHORIZED)
    
    ;; Validate DEA schedule
    (asserts! (or (is-eq dea-schedule SCHEDULE_II)
                  (is-eq dea-schedule SCHEDULE_III)
                  (is-eq dea-schedule SCHEDULE_IV)
                  (is-eq dea-schedule SCHEDULE_V)) ERR_INVALID_DATA)
    
    ;; Store dispensing report
    (map-set dispensing-reports
      { report-id: new-report-id }
      {
        pharmacy-id: tx-sender,
        patient-id: patient-id,
        prescriber-dea: prescriber-dea,
        prescriber-npi: prescriber-npi,
        drug-ndc: drug-ndc,
        drug-name: drug-name,
        drug-strength: drug-strength,
        quantity: quantity,
        days-supply: days-supply,
        fill-date: block-height,
        refills-remaining: refills-remaining,
        dea-schedule: dea-schedule,
        mme-value: mme-value,
        submission-timestamp: block-height
      }
    )
    
    ;; Update patient prescription index
    (map-set patient-prescriptions
      { patient-id: patient-id, prescription-index: new-patient-count }
      { report-id: new-report-id }
    )
    
    ;; Update patient prescription counter
    (map-set patient-rx-count
      { patient-id: patient-id }
      { count: new-patient-count, last-updated: block-height }
    )
    
    ;; Increment counters
    (var-set report-counter new-report-id)
    (var-set total-prescriptions (+ (var-get total-prescriptions) u1))
    
    ;; Assess risk if high MME
    (if (>= mme-value MAX_MME_DAILY)
      (flag-high-mme patient-id)
      true
    )
    
    (ok new-report-id)
  )
)

;; Query patient prescription history
(define-public (query-patient-history (patient-id (string-ascii 64)) (reason (string-ascii 200)))
  (let
    (
      (query-id (+ (var-get query-counter) u1))
    )
    ;; Verify provider is authorized
    (asserts! (is-provider-authorized tx-sender) ERR_UNAUTHORIZED)
    
    ;; Log the query for audit
    (map-set query-logs
      { query-id: query-id }
      {
        querying-provider: tx-sender,
        patient-id: patient-id,
        query-timestamp: block-height,
        query-reason: reason
      }
    )
    
    (var-set query-counter query-id)
    
    (ok {
      patient-id: patient-id,
      prescription-count: (get-patient-rx-count patient-id),
      risk-assessment: (get-risk-flags patient-id),
      query-id: query-id
    })
  )
)

;; Flag a patient concern
(define-public (flag-patient-concern
    (patient-id (string-ascii 64))
    (multiple-prescribers bool)
    (multiple-pharmacies bool)
    (overlapping-rx bool)
    (early-refills uint))
  (let
    (
      (current-flags (default-to 
        { risk-score: u0, multiple-prescribers: false, multiple-pharmacies: false,
          overlapping-rx: false, high-mme: false, early-refills: u0, last-assessment: u0 }
        (map-get? risk-flags { patient-id: patient-id })))
      (new-risk-score (calculate-risk-score multiple-prescribers multiple-pharmacies overlapping-rx early-refills))
    )
    ;; Only authorized providers can flag concerns
    (asserts! (is-provider-authorized tx-sender) ERR_UNAUTHORIZED)
    
    (map-set risk-flags
      { patient-id: patient-id }
      {
        risk-score: new-risk-score,
        multiple-prescribers: multiple-prescribers,
        multiple-pharmacies: multiple-pharmacies,
        overlapping-rx: overlapping-rx,
        high-mme: (get high-mme current-flags),
        early-refills: early-refills,
        last-assessment: block-height
      }
    )
    
    (if (>= new-risk-score HIGH_RISK_THRESHOLD)
      (var-set flagged-patients (+ (var-get flagged-patients) u1))
      true
    )
    
    (ok new-risk-score)
  )
)

;; Read-only Functions

;; Get dispensing report by ID
(define-read-only (get-dispensing-report (report-id uint))
  (ok (map-get? dispensing-reports { report-id: report-id }))
)

;; Get patient prescription count
(define-read-only (get-patient-rx-count (patient-id (string-ascii 64)))
  (default-to u0
    (get count (map-get? patient-rx-count { patient-id: patient-id })))
)

;; Get risk flags for patient
(define-read-only (get-risk-flags (patient-id (string-ascii 64)))
  (map-get? risk-flags { patient-id: patient-id })
)

;; Check if provider is authorized
(define-read-only (is-provider-authorized (provider-id principal))
  (default-to false
    (get authorized (map-get? authorized-providers { provider-id: provider-id })))
)

;; Check if pharmacy is registered
(define-read-only (is-pharmacy-registered (pharmacy-id principal))
  (default-to false
    (get registered (map-get? registered-pharmacies { pharmacy-id: pharmacy-id })))
)

;; Get system statistics
(define-read-only (get-system-stats)
  (ok {
    total-reports: (var-get report-counter),
    total-queries: (var-get query-counter),
    total-prescriptions: (var-get total-prescriptions),
    flagged-patients: (var-get flagged-patients)
  })
)

;; Get query log entry
(define-read-only (get-query-log (query-id uint))
  (ok (map-get? query-logs { query-id: query-id }))
)

;; Get patient prescription by index
(define-read-only (get-patient-prescription (patient-id (string-ascii 64)) (index uint))
  (match (map-get? patient-prescriptions { patient-id: patient-id, prescription-index: index })
    prescription-ref (get-dispensing-report (get report-id prescription-ref))
    ERR_NOT_FOUND
  )
)

;; Private Functions

;; Calculate risk score based on multiple factors
(define-private (calculate-risk-score 
    (multiple-prescribers bool)
    (multiple-pharmacies bool)
    (overlapping-rx bool)
    (early-refills uint))
  (let
    (
      (base-score u0)
      (prescriber-risk (if multiple-prescribers u30 u0))
      (pharmacy-risk (if multiple-pharmacies u20 u0))
      (overlap-risk (if overlapping-rx u25 u0))
      (refill-risk (* early-refills u5))
    )
    (+ base-score prescriber-risk pharmacy-risk overlap-risk refill-risk)
  )
)

;; Flag patient for high MME
(define-private (flag-high-mme (patient-id (string-ascii 64)))
  (let
    (
      (current-flags (default-to 
        { risk-score: u0, multiple-prescribers: false, multiple-pharmacies: false,
          overlapping-rx: false, high-mme: false, early-refills: u0, last-assessment: u0 }
        (map-get? risk-flags { patient-id: patient-id })))
    )
    (map-set risk-flags
      { patient-id: patient-id }
      {
        risk-score: (+ (get risk-score current-flags) u20),
        multiple-prescribers: (get multiple-prescribers current-flags),
        multiple-pharmacies: (get multiple-pharmacies current-flags),
        overlapping-rx: (get overlapping-rx current-flags),
        high-mme: true,
        early-refills: (get early-refills current-flags),
        last-assessment: block-height
      }
    )
    true
  )
)

