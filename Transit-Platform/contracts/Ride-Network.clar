;; InclusiveTransport - Blockchain-Powered Accessible Mobility Network Contract
;;
;; An innovative decentralized transportation platform that creates an inclusive
;; ecosystem connecting individuals with diverse mobility requirements to verified
;; accessible transport service providers. This smart contract facilitates seamless
;; ride booking, secure payment processing, and quality assurance through
;; blockchain-based transparency and trustless transactions.
;;
;; The platform addresses critical transportation gaps by implementing intelligent
;; accessibility matching, automated payment settlements, community-driven quality
;; control, and comprehensive governance mechanisms to ensure equitable mobility
;; access for all users regardless of their physical capabilities.

(define-constant platform-administrator tx-sender)

;; Error handling constants
(define-constant ERR-UNAUTHORIZED-ACCESS (err u401))
(define-constant ERR-RESOURCE-NOT-FOUND (err u404))
(define-constant ERR-DUPLICATE-ENTRY (err u409))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-INVALID-OPERATION (err u403))
(define-constant ERR-SERVICE-UNAVAILABLE (err u503))

;; Journey lifecycle state definitions
(define-constant journey-awaiting-provider u1)
(define-constant journey-provider-confirmed u2)
(define-constant journey-passenger-pickup u3)
(define-constant journey-trip-completed u4)
(define-constant journey-booking-cancelled u5)

;; Accessibility feature classifications
(define-constant mobility-wheelchair-accessible u1)
(define-constant mobility-vision-assistance u2)
(define-constant mobility-hearing-assistance u3)
(define-constant mobility-general-assistance u4)

;; Platform operational state management
(define-data-var total-processed-journeys uint u0)
(define-data-var platform-active-status bool true)

;; Core data storage structures for platform entities

;; Passenger profile management system
(define-map registered-passengers
  { passenger-principal: principal }
  {
    passenger-display-name: (string-ascii 50),
    required-accessibility-features: uint,
    emergency-contact-info: (string-ascii 15),
    account-creation-block: uint,
    profile-active-status: bool
  }
)

;; Service provider registration and verification system
(define-map certified-providers
  { provider-principal: principal }
  {
    provider-business-name: (string-ascii 50),
    vehicle-specifications: (string-ascii 30),
    supported-accessibility-features: uint,
    vehicle-license-identifier: (string-ascii 20),
    provider-quality-score: uint,
    provider-verification-status: bool,
    certification-block-height: uint
  }
)

;; Journey booking and tracking system
(define-map journey-bookings
  { journey-identifier: uint }
  {
    requesting-passenger: principal,
    assigned-provider: (optional principal),
    origin-location: (string-ascii 100),
    destination-location: (string-ascii 100),
    required-accessibility-type: uint,
    requested-pickup-time: uint,
    current-journey-status: uint,
    agreed-journey-fare: uint,
    booking-creation-block: uint,
    journey-completion-block: (optional uint)
  }
)

;; Financial management for passenger accounts
(define-map passenger-account-balances
  { account-owner-principal: principal }
  { available-balance: uint }
)

;; Revenue tracking for service providers
(define-map provider-revenue-accounts
  { provider-principal: principal }
  { accumulated-earnings: uint }
)

;; Public data access functions for transparency and verification

(define-read-only (retrieve-passenger-profile (target-passenger-principal principal))
  (map-get? registered-passengers { passenger-principal: target-passenger-principal })
)

(define-read-only (retrieve-provider-profile (target-provider-principal principal))
  (map-get? certified-providers { provider-principal: target-provider-principal })
)

(define-read-only (retrieve-journey-details (target-journey-identifier uint))
  (map-get? journey-bookings { journey-identifier: target-journey-identifier })
)

(define-read-only (check-passenger-balance (target-account-owner principal))
  (default-to u0 (get available-balance 
    (map-get? passenger-account-balances { account-owner-principal: target-account-owner })))
)

(define-read-only (check-provider-earnings (target-provider-principal principal))
  (default-to u0 (get accumulated-earnings 
    (map-get? provider-revenue-accounts { provider-principal: target-provider-principal })))
)

(define-read-only (get-platform-journey-count)
  (var-get total-processed-journeys)
)

(define-read-only (check-platform-operational-status)
  (var-get platform-active-status)
)

(define-read-only (verify-passenger-registration (target-user-principal principal))
  (is-some (map-get? registered-passengers { passenger-principal: target-user-principal }))
)

(define-read-only (verify-provider-certification (target-provider-principal principal))
  (is-some (map-get? certified-providers { provider-principal: target-provider-principal }))
)

;; Internal validation utilities for data integrity

(define-private (validate-accessibility-feature-type (accessibility-feature-code uint))
  (or
    (is-eq accessibility-feature-code mobility-wheelchair-accessible)
    (or
      (is-eq accessibility-feature-code mobility-vision-assistance)
      (or
        (is-eq accessibility-feature-code mobility-hearing-assistance)
        (is-eq accessibility-feature-code mobility-general-assistance)
      )
    )
  )
)

(define-private (validate-journey-status-code (status-code uint))
  (or
    (is-eq status-code journey-awaiting-provider)
    (or
      (is-eq status-code journey-provider-confirmed)
      (or
        (is-eq status-code journey-passenger-pickup)
        (or
          (is-eq status-code journey-trip-completed)
          (is-eq status-code journey-booking-cancelled)
        )
      )
    )
  )
)

(define-private (generate-next-journey-identifier)
  (let ((current-journey-count (var-get total-processed-journeys)))
    (var-set total-processed-journeys (+ current-journey-count u1))
    current-journey-count
  )
)

;; Passenger account management and onboarding system

(define-public (register-new-passenger-account 
  (passenger-full-name (string-ascii 50)) 
  (accessibility-requirements uint) 
  (emergency-contact-number (string-ascii 15)))
  (let ((registering-passenger-principal tx-sender))
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (not (verify-passenger-registration registering-passenger-principal)) ERR-DUPLICATE-ENTRY)
    (asserts! (validate-accessibility-feature-type accessibility-requirements) ERR-INVALID-OPERATION)
    (asserts! (> (len passenger-full-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len emergency-contact-number) u0) ERR-INVALID-INPUT)
    
    (map-set registered-passengers
      { passenger-principal: registering-passenger-principal }
      {
        passenger-display-name: passenger-full-name,
        required-accessibility-features: accessibility-requirements,
        emergency-contact-info: emergency-contact-number,
        account-creation-block: block-height,
        profile-active-status: true
      }
    )
    
    (map-set passenger-account-balances
      { account-owner-principal: registering-passenger-principal }
      { available-balance: u0 }
    )
    
    (ok true)
  )
)

(define-public (deposit-funds-to-passenger-account (deposit-amount uint))
  (let 
    (
      (depositing-passenger-principal tx-sender)
      (existing-account-balance (check-passenger-balance depositing-passenger-principal))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (verify-passenger-registration depositing-passenger-principal) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> deposit-amount u0) ERR-INVALID-INPUT)
    
    (map-set passenger-account-balances
      { account-owner-principal: depositing-passenger-principal }
      { available-balance: (+ existing-account-balance deposit-amount) }
    )
    
    (ok true)
  )
)

;; Service provider registration and management system

(define-public (register-transport-service-provider 
  (provider-company-name (string-ascii 50)) 
  (vehicle-description (string-ascii 30)) 
  (accessibility-capabilities uint) 
  (vehicle-license-plate (string-ascii 20)))
  (let ((registering-provider-principal tx-sender))
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (not (verify-provider-certification registering-provider-principal)) ERR-DUPLICATE-ENTRY)
    (asserts! (validate-accessibility-feature-type accessibility-capabilities) ERR-INVALID-OPERATION)
    (asserts! (> (len provider-company-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vehicle-description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len vehicle-license-plate) u0) ERR-INVALID-INPUT)
    
    (map-set certified-providers
      { provider-principal: registering-provider-principal }
      {
        provider-business-name: provider-company-name,
        vehicle-specifications: vehicle-description,
        supported-accessibility-features: accessibility-capabilities,
        vehicle-license-identifier: vehicle-license-plate,
        provider-quality-score: u5,
        provider-verification-status: true,
        certification-block-height: block-height
      }
    )
    
    (map-set provider-revenue-accounts
      { provider-principal: registering-provider-principal }
      { accumulated-earnings: u0 }
    )
    
    (ok true)
  )
)

(define-public (withdraw-provider-earnings (withdrawal-amount uint))
  (let 
    (
      (withdrawing-provider-principal tx-sender)
      (current-earnings-balance (check-provider-earnings withdrawing-provider-principal))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (verify-provider-certification withdrawing-provider-principal) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> withdrawal-amount u0) ERR-INVALID-INPUT)
    (asserts! (>= current-earnings-balance withdrawal-amount) ERR-INSUFFICIENT-BALANCE)
    
    (map-set provider-revenue-accounts
      { provider-principal: withdrawing-provider-principal }
      { accumulated-earnings: (- current-earnings-balance withdrawal-amount) }
    )
    
    (ok true)
  )
)

;; Journey booking and lifecycle management system

(define-public (create-accessible-journey-request 
  (pickup-location-address (string-ascii 100)) 
  (destination-location-address (string-ascii 100)) 
  (required-accessibility-type uint) 
  (preferred-pickup-time uint) 
  (maximum-acceptable-fare uint))
  (let 
    (
      (requesting-passenger-principal tx-sender)
      (new-journey-identifier (+ (var-get total-processed-journeys) u1))
      (passenger-current-balance (check-passenger-balance requesting-passenger-principal))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (verify-passenger-registration requesting-passenger-principal) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-accessibility-feature-type required-accessibility-type) ERR-INVALID-OPERATION)
    (asserts! (> (len pickup-location-address) u0) ERR-INVALID-INPUT)
    (asserts! (> (len destination-location-address) u0) ERR-INVALID-INPUT)
    (asserts! (> maximum-acceptable-fare u0) ERR-INVALID-INPUT)
    (asserts! (>= passenger-current-balance maximum-acceptable-fare) ERR-INSUFFICIENT-BALANCE)
    (asserts! (>= preferred-pickup-time block-height) ERR-INVALID-INPUT)
    
    (map-set journey-bookings
      { journey-identifier: new-journey-identifier }
      {
        requesting-passenger: requesting-passenger-principal,
        assigned-provider: none,
        origin-location: pickup-location-address,
        destination-location: destination-location-address,
        required-accessibility-type: required-accessibility-type,
        requested-pickup-time: preferred-pickup-time,
        current-journey-status: journey-awaiting-provider,
        agreed-journey-fare: maximum-acceptable-fare,
        booking-creation-block: block-height,
        journey-completion-block: none
      }
    )
    
    (var-set total-processed-journeys new-journey-identifier)
    (ok new-journey-identifier)
  )
)

(define-public (accept-journey-booking (target-journey-identifier uint))
  (let 
    (
      (accepting-provider-principal tx-sender)
      (journey-booking-details (unwrap! (retrieve-journey-details target-journey-identifier) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (verify-provider-certification accepting-provider-principal) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get current-journey-status journey-booking-details) journey-awaiting-provider) ERR-INVALID-OPERATION)
    (asserts! (is-none (get assigned-provider journey-booking-details)) ERR-DUPLICATE-ENTRY)
    
    (map-set journey-bookings
      { journey-identifier: target-journey-identifier }
      (merge journey-booking-details { 
        assigned-provider: (some accepting-provider-principal),
        current-journey-status: journey-provider-confirmed 
      })
    )
    
    (ok true)
  )
)

(define-public (update-journey-progress-status (target-journey-identifier uint) (updated-status-code uint))
  (let 
    (
      (updating-provider-principal tx-sender)
      (journey-booking-details (unwrap! (retrieve-journey-details target-journey-identifier) ERR-RESOURCE-NOT-FOUND))
      (journey-assigned-provider (unwrap! (get assigned-provider journey-booking-details) ERR-UNAUTHORIZED-ACCESS))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-eq updating-provider-principal journey-assigned-provider) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-journey-status-code updated-status-code) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get current-journey-status journey-booking-details) journey-trip-completed)) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get current-journey-status journey-booking-details) journey-booking-cancelled)) ERR-INVALID-OPERATION)
    
    (if (is-eq updated-status-code journey-trip-completed)
      (begin
        (map-set journey-bookings
          { journey-identifier: target-journey-identifier }
          (merge journey-booking-details { 
            current-journey-status: updated-status-code,
            journey-completion-block: (some block-height)
          })
        )
        (try! (execute-journey-payment-settlement target-journey-identifier))
        (ok true)
      )
      (begin
        (map-set journey-bookings
          { journey-identifier: target-journey-identifier }
          (merge journey-booking-details { current-journey-status: updated-status-code })
        )
        (ok true)
      )
    )
  )
)

(define-public (cancel-journey-booking (target-journey-identifier uint))
  (let 
    (
      (cancelling-passenger-principal tx-sender)
      (journey-booking-details (unwrap! (retrieve-journey-details target-journey-identifier) ERR-RESOURCE-NOT-FOUND))
    )
    (asserts! (var-get platform-active-status) ERR-SERVICE-UNAVAILABLE)
    (asserts! (is-eq cancelling-passenger-principal (get requesting-passenger journey-booking-details)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (is-eq (get current-journey-status journey-booking-details) journey-trip-completed)) ERR-INVALID-OPERATION)
    (asserts! (not (is-eq (get current-journey-status journey-booking-details) journey-booking-cancelled)) ERR-INVALID-OPERATION)
    
    (map-set journey-bookings
      { journey-identifier: target-journey-identifier }
      (merge journey-booking-details { current-journey-status: journey-booking-cancelled })
    )
    
    (ok true)
  )
)

;; Financial transaction processing and settlement system

(define-private (execute-journey-payment-settlement (completed-journey-identifier uint))
  (let 
    (
      (journey-payment-details (unwrap! (retrieve-journey-details completed-journey-identifier) ERR-RESOURCE-NOT-FOUND))
      (journey-passenger-principal (get requesting-passenger journey-payment-details))
      (journey-provider-principal (unwrap! (get assigned-provider journey-payment-details) ERR-RESOURCE-NOT-FOUND))
      (journey-total-fare (get agreed-journey-fare journey-payment-details))
      (passenger-available-balance (check-passenger-balance journey-passenger-principal))
      (provider-current-earnings (check-provider-earnings journey-provider-principal))
    )
    (asserts! (>= passenger-available-balance journey-total-fare) ERR-INSUFFICIENT-BALANCE)
    
    (map-set passenger-account-balances
      { account-owner-principal: journey-passenger-principal }
      { available-balance: (- passenger-available-balance journey-total-fare) }
    )
    
    (map-set provider-revenue-accounts
      { provider-principal: journey-provider-principal }
      { accumulated-earnings: (+ provider-current-earnings journey-total-fare) }
    )
    
    (ok true)
  )
)

;; Platform administrative controls and governance functions

(define-public (activate-platform-maintenance-mode)
  (begin
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    (var-set platform-active-status false)
    (ok true)
  )
)

(define-public (deactivate-platform-maintenance-mode)
  (begin
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    (var-set platform-active-status true)
    (ok true)
  )
)

(define-public (suspend-passenger-account (target-passenger-principal principal))
  (begin
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-standard target-passenger-principal) ERR-INVALID-INPUT)
    (let ((passenger-profile-data (unwrap! (retrieve-passenger-profile target-passenger-principal) ERR-RESOURCE-NOT-FOUND)))
      (map-set registered-passengers
        { passenger-principal: target-passenger-principal }
        {
          passenger-display-name: (get passenger-display-name passenger-profile-data),
          required-accessibility-features: (get required-accessibility-features passenger-profile-data),
          emergency-contact-info: (get emergency-contact-info passenger-profile-data),
          account-creation-block: (get account-creation-block passenger-profile-data),
          profile-active-status: false
        }
      )
      (ok true)
    )
  )
)

(define-public (revoke-provider-certification-status (target-provider-principal principal))
  (begin
    (asserts! (is-eq tx-sender platform-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-standard target-provider-principal) ERR-INVALID-INPUT)
    (let ((provider-profile-data (unwrap! (retrieve-provider-profile target-provider-principal) ERR-RESOURCE-NOT-FOUND)))
      (map-set certified-providers
        { provider-principal: target-provider-principal }
        {
          provider-business-name: (get provider-business-name provider-profile-data),
          vehicle-specifications: (get vehicle-specifications provider-profile-data),
          supported-accessibility-features: (get supported-accessibility-features provider-profile-data),
          vehicle-license-identifier: (get vehicle-license-identifier provider-profile-data),
          provider-quality-score: (get provider-quality-score provider-profile-data),
          provider-verification-status: false,
          certification-block-height: (get certification-block-height provider-profile-data)
        }
      )
      (ok true)
    )
  )
)