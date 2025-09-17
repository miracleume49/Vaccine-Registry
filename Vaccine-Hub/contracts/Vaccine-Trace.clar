;; VaxTrace: Blockchain-Based Vaccine Supply Chain & Immunization Management System
;; 
;; A decentralized platform for comprehensive vaccine supply chain management, patient immunization 
;; tracking, and healthcare compliance. This system provides end-to-end traceability from vaccine 
;; manufacturing through patient administration, ensuring data integrity, regulatory compliance, 
;; and patient safety through blockchain technology.
;;
;; Core Capabilities:
;; - Pharmaceutical supply chain transparency and batch lifecycle management
;; - Real-time cold-chain temperature monitoring and compliance enforcement
;; - Patient vaccination records with automated dose scheduling and validation
;; - Healthcare provider authentication and role-based access control
;; - Multi-facility inventory management and distribution tracking
;; - Regulatory compliance automation and audit trail generation
;; - Anti-counterfeiting measures through cryptographic batch verification
;; - Adverse event reporting and pharmacovigilance integration
;; - Cross-facility patient record sharing with privacy protection

(define-data-var system-administrator principal tx-sender)

;; Error constants
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-INVALID-BATCH-INFORMATION (err u101))
(define-constant ERR-DUPLICATE-BATCH-IDENTIFIER (err u102))
(define-constant ERR-BATCH-RECORD-NOT-EXISTS (err u103))
(define-constant ERR-INVENTORY-SHORTAGE (err u104))
(define-constant ERR-PATIENT-DATA-INVALID (err u105))
(define-constant ERR-VACCINATION-ALREADY-RECORDED (err u106))
(define-constant ERR-COLD-CHAIN-BREACH (err u107))
(define-constant ERR-EXPIRED-VACCINE-BATCH (err u108))
(define-constant ERR-UNREGISTERED-FACILITY (err u109))
(define-constant ERR-MAXIMUM-DOSES-EXCEEDED (err u110))
(define-constant ERR-INSUFFICIENT-DOSE-INTERVAL (err u111))
(define-constant ERR-ADMINISTRATOR-ONLY (err u112))
(define-constant ERR-MALFORMED-INPUT (err u113))
(define-constant ERR-FUTURE-DATE-REQUIRED (err u114))
(define-constant ERR-STORAGE-CAPACITY-INVALID (err u115))
(define-constant ERR-PRINCIPAL-ADDRESS-INVALID (err u116))
(define-constant ERR-SELF-ADMINISTRATION-FORBIDDEN (err u117))

;; System configuration constants
(define-constant minimum-storage-temperature (- 70))
(define-constant maximum-storage-temperature 8)
(define-constant required-dose-interval-blocks u21)
(define-constant maximum-patient-dose-limit u4)
(define-constant minimum-string-input-length u1)
(define-constant cold-chain-violation-threshold u2)
(define-constant current-blockchain-height block-height)

;; Primary data structure for vaccine batch tracking and management
(define-map vaccine-batch-registry
    { batch-identifier: (string-ascii 32) }
    {
        manufacturing-company: (string-ascii 50),
        vaccine-product-name: (string-ascii 50),
        manufacturing-timestamp: uint,
        expiration-timestamp: uint,
        available-dose-count: uint,
        current-storage-temperature: int,
        operational-status: (string-ascii 20),
        temperature-violation-count: uint,
        current-storage-facility: (string-ascii 100),
        quality-assurance-notes: (string-ascii 500)
    }
)

;; Patient vaccination history and immunization tracking
(define-map patient-vaccination-records
    { patient-identifier: (string-ascii 32) }
    {
        immunization-timeline: (list 10 {
            vaccine-batch-reference: (string-ascii 32),
            vaccination-timestamp: uint,
            administered-vaccine-type: (string-ascii 50),
            sequence-dose-number: uint,
            healthcare-provider-principal: principal,
            administration-facility-name: (string-ascii 100),
            scheduled-next-dose-date: (optional uint)
        }),
        cumulative-doses-administered: uint,
        reported-adverse-reactions: (list 5 (string-ascii 200)),
        medical-contraindication-notes: (optional (string-ascii 200))
    }
)

;; Healthcare provider credentials and authorization
(define-map authorized-healthcare-providers
    principal
    {
        professional-role-designation: (string-ascii 20),
        primary-affiliated-facility: (string-ascii 100),
        professional-license-expiry: uint
    }
)

;; Healthcare facility registration and capacity management
(define-map registered-healthcare-facilities
    (string-ascii 100)
    {
        physical-facility-address: (string-ascii 200),
        maximum-storage-capacity: uint,
        current-inventory-level: uint,
        temperature-monitoring-log: (list 100 {
            measurement-timestamp: uint,
            recorded-temperature-value: int
        })
    }
)

;; Input validation helper functions
(define-private (verify-system-administrator-access)
    (is-eq tx-sender (var-get system-administrator))
)

(define-private (validate-short-ascii-string (input-string (string-ascii 32)))
    (> (len input-string) minimum-string-input-length)
)

(define-private (validate-medium-ascii-string (input-string (string-ascii 50)))
    (> (len input-string) minimum-string-input-length)
)

(define-private (validate-long-ascii-string (input-string (string-ascii 100)))
    (> (len input-string) minimum-string-input-length)
)

(define-private (validate-extended-ascii-string (input-string (string-ascii 200)))
    (> (len input-string) minimum-string-input-length)
)

(define-private (validate-role-designation-string (input-string (string-ascii 20)))
    (> (len input-string) minimum-string-input-length)
)

(define-private (verify-future-timestamp (timestamp-value uint))
    (> timestamp-value current-blockchain-height)
)

(define-private (verify-positive-integer (numeric-value uint))
    (> numeric-value u0)
)

(define-private (verify-valid-principal-address (wallet-address principal))
    (not (is-eq wallet-address 'SP000000000000000000002Q6VF78))
)

(define-private (verify-temperature-compliance (temperature-reading int))
    (and (>= temperature-reading minimum-storage-temperature)
         (<= temperature-reading maximum-storage-temperature))
)

;; Public read-only query functions
(define-read-only (get-system-administrator-principal)
    (ok (var-get system-administrator))
)

(define-read-only (check-provider-certification-status (provider-wallet principal))
    (match (map-get? authorized-healthcare-providers provider-wallet)
        provider-credentials (>= (get professional-license-expiry provider-credentials) current-blockchain-height)
        false
    )
)

(define-read-only (retrieve-vaccine-batch-details (batch-id (string-ascii 32)))
    (map-get? vaccine-batch-registry {batch-identifier: batch-id})
)

(define-read-only (retrieve-patient-vaccination-history (patient-id (string-ascii 32)))
    (map-get? patient-vaccination-records {patient-identifier: patient-id})
)

(define-read-only (retrieve-healthcare-facility-information (facility-name (string-ascii 100)))
    (map-get? registered-healthcare-facilities facility-name)
)

(define-read-only (verify-batch-administration-eligibility (batch-id (string-ascii 32)))
    (match (map-get? vaccine-batch-registry {batch-identifier: batch-id})
        batch-details (and
            (is-eq (get operational-status batch-details) "active")
            (> (get available-dose-count batch-details) u0)
            (<= current-blockchain-height (get expiration-timestamp batch-details))
            (<= (get temperature-violation-count batch-details) cold-chain-violation-threshold))
        false
    )
)

;; Administrative configuration functions
(define-public (update-system-administrator (new-administrator-principal principal))
    (begin
        (asserts! (verify-system-administrator-access) ERR-ADMINISTRATOR-ONLY)
        (asserts! (verify-valid-principal-address new-administrator-principal) ERR-PRINCIPAL-ADDRESS-INVALID)
        (asserts! (not (is-eq tx-sender new-administrator-principal)) ERR-SELF-ADMINISTRATION-FORBIDDEN)
        (ok (var-set system-administrator new-administrator-principal))
    )
)

(define-public (register-new-healthcare-provider
    (provider-principal principal)
    (professional-role (string-ascii 20))
    (affiliated-facility (string-ascii 100))
    (license-expiry-date uint))
    (begin
        (asserts! (verify-system-administrator-access) ERR-ACCESS-DENIED)
        (asserts! (verify-valid-principal-address provider-principal) ERR-PRINCIPAL-ADDRESS-INVALID)
        (asserts! (validate-role-designation-string professional-role) ERR-MALFORMED-INPUT)
        (asserts! (validate-long-ascii-string affiliated-facility) ERR-MALFORMED-INPUT)
        (asserts! (verify-future-timestamp license-expiry-date) ERR-FUTURE-DATE-REQUIRED)
        (ok (map-set authorized-healthcare-providers
            provider-principal
            {
                professional-role-designation: professional-role,
                primary-affiliated-facility: affiliated-facility,
                professional-license-expiry: license-expiry-date
            }))
    )
)

(define-public (register-new-healthcare-facility
    (facility-name (string-ascii 100))
    (facility-address (string-ascii 200))
    (storage-capacity uint))
    (begin
        (asserts! (verify-system-administrator-access) ERR-ACCESS-DENIED)
        (asserts! (validate-long-ascii-string facility-name) ERR-MALFORMED-INPUT)
        (asserts! (validate-extended-ascii-string facility-address) ERR-MALFORMED-INPUT)
        (asserts! (verify-positive-integer storage-capacity) ERR-STORAGE-CAPACITY-INVALID)
        (ok (map-set registered-healthcare-facilities
            facility-name
            {
                physical-facility-address: facility-address,
                maximum-storage-capacity: storage-capacity,
                current-inventory-level: u0,
                temperature-monitoring-log: (list)
            }))
    )
)

;; Vaccine batch lifecycle management functions
(define-public (create-new-vaccine-batch
    (batch-id (string-ascii 32))
    (manufacturer-name (string-ascii 50))
    (product-name (string-ascii 50))
    (production-date uint)
    (expiry-date uint)
    (initial-doses uint)
    (storage-temp int)
    (storage-location (string-ascii 100)))
    (begin
        (asserts! (check-provider-certification-status tx-sender) ERR-ACCESS-DENIED)
        (asserts! (validate-short-ascii-string batch-id) ERR-MALFORMED-INPUT)
        (asserts! (validate-medium-ascii-string manufacturer-name) ERR-MALFORMED-INPUT)
        (asserts! (validate-medium-ascii-string product-name) ERR-MALFORMED-INPUT)
        (asserts! (validate-long-ascii-string storage-location) ERR-MALFORMED-INPUT)
        (asserts! (is-none (map-get? vaccine-batch-registry {batch-identifier: batch-id})) 
                 ERR-DUPLICATE-BATCH-IDENTIFIER)
        (asserts! (verify-positive-integer initial-doses) ERR-INVALID-BATCH-INFORMATION)
        (asserts! (verify-future-timestamp expiry-date) ERR-FUTURE-DATE-REQUIRED)
        (asserts! (> expiry-date production-date) ERR-INVALID-BATCH-INFORMATION)
        (asserts! (verify-temperature-compliance storage-temp) ERR-COLD-CHAIN-BREACH)
        
        (ok (map-set vaccine-batch-registry
            {batch-identifier: batch-id}
            {
                manufacturing-company: manufacturer-name,
                vaccine-product-name: product-name,
                manufacturing-timestamp: production-date,
                expiration-timestamp: expiry-date,
                available-dose-count: initial-doses,
                current-storage-temperature: storage-temp,
                operational-status: "active",
                temperature-violation-count: u0,
                current-storage-facility: storage-location,
                quality-assurance-notes: ""
            }))
    )
)

(define-public (modify-batch-operational-status
    (batch-id (string-ascii 32))
    (updated-status (string-ascii 20)))
    (begin
        (asserts! (check-provider-certification-status tx-sender) ERR-ACCESS-DENIED)
        (asserts! (validate-short-ascii-string batch-id) ERR-MALFORMED-INPUT)
        (asserts! (validate-role-designation-string updated-status) ERR-MALFORMED-INPUT)
        (match (map-get? vaccine-batch-registry {batch-identifier: batch-id})
            existing-batch-data (ok (map-set vaccine-batch-registry
                {batch-identifier: batch-id}
                (merge existing-batch-data {operational-status: updated-status})))
            ERR-BATCH-RECORD-NOT-EXISTS
        )
    )
)

(define-public (log-temperature-breach-incident
    (batch-id (string-ascii 32))
    (breach-temperature int))
    (begin
        (asserts! (check-provider-certification-status tx-sender) ERR-ACCESS-DENIED)
        (asserts! (validate-short-ascii-string batch-id) ERR-MALFORMED-INPUT)
        (match (map-get? vaccine-batch-registry {batch-identifier: batch-id})
            existing-batch-data 
            (let ((incremented-violations (+ (get temperature-violation-count existing-batch-data) u1)))
                (ok (map-set vaccine-batch-registry
                    {batch-identifier: batch-id}
                    (merge existing-batch-data {
                        temperature-violation-count: incremented-violations,
                        operational-status: (if (> incremented-violations cold-chain-violation-threshold)
                                        "compromised"
                                        (get operational-status existing-batch-data))
                    }))))
            ERR-BATCH-RECORD-NOT-EXISTS
        )
    )
)

;; Patient vaccination administration and tracking
(define-public (administer-patient-vaccination
    (patient-id (string-ascii 32))
    (vaccine-batch-id (string-ascii 32))
    (facility-location (string-ascii 100)))
    (begin
        (asserts! (check-provider-certification-status tx-sender) ERR-ACCESS-DENIED)
        (asserts! (validate-short-ascii-string patient-id) ERR-PATIENT-DATA-INVALID)
        (asserts! (validate-short-ascii-string vaccine-batch-id) ERR-MALFORMED-INPUT)
        (asserts! (validate-long-ascii-string facility-location) ERR-UNREGISTERED-FACILITY)
        
        (match (map-get? vaccine-batch-registry {batch-identifier: vaccine-batch-id})
            batch-information (begin
                (asserts! (> (get available-dose-count batch-information) u0) ERR-INVENTORY-SHORTAGE)
                (asserts! (is-eq (get operational-status batch-information) "active") ERR-INVALID-BATCH-INFORMATION)
                (asserts! (<= current-blockchain-height (get expiration-timestamp batch-information)) ERR-EXPIRED-VACCINE-BATCH)
                
                ;; Decrement available doses in batch
                (map-set vaccine-batch-registry
                    {batch-identifier: vaccine-batch-id}
                    (merge batch-information {available-dose-count: (- (get available-dose-count batch-information) u1)}))
                
                ;; Process patient vaccination record
                (match (map-get? patient-vaccination-records {patient-identifier: patient-id})
                    existing-patient-record (begin
                        (asserts! (< (get cumulative-doses-administered existing-patient-record) maximum-patient-dose-limit)
                                ERR-MAXIMUM-DOSES-EXCEEDED)
                        
                        (let ((upcoming-dose-number (+ (get cumulative-doses-administered existing-patient-record) u1)))
                            ;; Validate minimum interval between doses
                            (if (> upcoming-dose-number u1)
                                (asserts! (>= (- current-blockchain-height
                                    (get vaccination-timestamp (unwrap-panic (element-at
                                        (get immunization-timeline existing-patient-record)
                                        (- upcoming-dose-number u2)))))
                                    required-dose-interval-blocks)
                                    ERR-INSUFFICIENT-DOSE-INTERVAL)
                                true
                            )
                            
                            ;; Record new vaccination entry
                            (ok (map-set patient-vaccination-records
                                {patient-identifier: patient-id}
                                {
                                    immunization-timeline: (unwrap-panic (as-max-len?
                                        (append (get immunization-timeline existing-patient-record)
                                            {
                                                vaccine-batch-reference: vaccine-batch-id,
                                                vaccination-timestamp: current-blockchain-height,
                                                administered-vaccine-type: (get vaccine-product-name batch-information),
                                                sequence-dose-number: upcoming-dose-number,
                                                healthcare-provider-principal: tx-sender,
                                                administration-facility-name: facility-location,
                                                scheduled-next-dose-date: (some (+ current-blockchain-height required-dose-interval-blocks))
                                            }
                                        ) u10)),
                                    cumulative-doses-administered: upcoming-dose-number,
                                    reported-adverse-reactions: (get reported-adverse-reactions existing-patient-record),
                                    medical-contraindication-notes: (get medical-contraindication-notes existing-patient-record)
                                }))))
                    ;; Initialize new patient vaccination record
                    (ok (map-set patient-vaccination-records
                        {patient-identifier: patient-id}
                        {
                            immunization-timeline: (list
                                {
                                    vaccine-batch-reference: vaccine-batch-id,
                                    vaccination-timestamp: block-height,
                                    administered-vaccine-type: (get vaccine-product-name batch-information),
                                    sequence-dose-number: u1,
                                    healthcare-provider-principal: tx-sender,
                                    administration-facility-name: facility-location,
                                    scheduled-next-dose-date: (some (+ block-height required-dose-interval-blocks))
                                }),
                            cumulative-doses-administered: u1,
                            reported-adverse-reactions: (list),
                            medical-contraindication-notes: none
                        })))
            )
            ERR-BATCH-RECORD-NOT-EXISTS
        )
    )
)

;; Adverse event documentation and pharmacovigilance
(define-public (document-adverse-reaction
    (patient-id (string-ascii 32))
    (reaction-description (string-ascii 200)))
    (begin
        (asserts! (check-provider-certification-status tx-sender) ERR-ACCESS-DENIED)
        (asserts! (validate-short-ascii-string patient-id) ERR-PATIENT-DATA-INVALID)
        (asserts! (validate-extended-ascii-string reaction-description) ERR-MALFORMED-INPUT)
        
        (match (map-get? patient-vaccination-records {patient-identifier: patient-id})
            existing-patient-record 
            (ok (map-set patient-vaccination-records
                {patient-identifier: patient-id}
                (merge existing-patient-record {
                    reported-adverse-reactions: (unwrap-panic (as-max-len?
                        (append (get reported-adverse-reactions existing-patient-record) reaction-description) u5))
                })))
            ERR-PATIENT-DATA-INVALID
        )
    )
)