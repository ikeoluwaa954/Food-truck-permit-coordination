;; Food Truck Permit Manager Contract
;; Manages location permits, health inspections, route scheduling, and event coordination for food trucks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-expired (err u105))
(define-constant err-not-approved (err u106))
(define-constant err-conflict (err u107))
(define-constant err-inspection-failed (err u108))

;; Data Variables
(define-data-var truck-id-nonce uint u0)
(define-data-var permit-id-nonce uint u0)
(define-data-var inspection-id-nonce uint u0)
(define-data-var route-id-nonce uint u0)
(define-data-var event-id-nonce uint u0)

;; Data Maps

;; Food Truck Registry
(define-map food-trucks
  { truck-id: uint }
  {
    owner: principal,
    truck-name: (string-ascii 100),
    cuisine-type: (string-ascii 100),
    registered-at: uint,
    active: bool,
    compliance-status: bool
  }
)

;; Owner to Truck ID mapping
(define-map owner-trucks
  { owner: principal }
  { truck-id: uint }
)

;; Location Permits
(define-map permits
  { permit-id: uint }
  {
    truck-id: uint,
    location: (string-ascii 200),
    issued-at: uint,
    expires-at: uint,
    approved: bool,
    active: bool
  }
)

;; Health Inspections
(define-map inspections
  { inspection-id: uint }
  {
    truck-id: uint,
    permit-id: uint,
    inspector: principal,
    scheduled-date: uint,
    completed: bool,
    passed: bool,
    violations: (string-ascii 500),
    inspection-date: uint
  }
)

;; Route Schedules
(define-map routes
  { route-id: uint }
  {
    truck-id: uint,
    date: uint,
    start-time: uint,
    end-time: uint,
    location: (string-ascii 200),
    permit-id: uint,
    confirmed: bool
  }
)

;; Event Bookings
(define-map events
  { event-id: uint }
  {
    truck-id: uint,
    event-name: (string-ascii 200),
    event-date: uint,
    location: (string-ascii 200),
    fee: uint,
    paid: bool,
    confirmed: bool
  }
)

;; Read-only functions

(define-read-only (get-truck (truck-id uint))
  (map-get? food-trucks { truck-id: truck-id })
)

(define-read-only (get-owner-truck (owner principal))
  (map-get? owner-trucks { owner: owner })
)

(define-read-only (get-permit (permit-id uint))
  (map-get? permits { permit-id: permit-id })
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections { inspection-id: inspection-id })
)

(define-read-only (get-route (route-id uint))
  (map-get? routes { route-id: route-id })
)

(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

(define-read-only (is-permit-valid (permit-id uint))
  (match (get-permit permit-id)
    permit-data
      (and
        (get active permit-data)
        (get approved permit-data)
        (> (get expires-at permit-data) stacks-block-height)
      )
    false
  )
)

(define-read-only (check-compliance (truck-id uint))
  (match (get-truck truck-id)
    truck-data (get compliance-status truck-data)
    false
  )
)

;; Public functions

;; Register a new food truck
(define-public (register-truck (truck-name (string-ascii 100)) (cuisine-type (string-ascii 100)))
  (let
    (
      (new-truck-id (+ (var-get truck-id-nonce) u1))
      (caller tx-sender)
    )
    ;; Check if owner already has a truck
    (asserts! (is-none (get-owner-truck caller)) err-already-exists)
    
    ;; Create truck record
    (map-set food-trucks
      { truck-id: new-truck-id }
      {
        owner: caller,
        truck-name: truck-name,
        cuisine-type: cuisine-type,
        registered-at: stacks-block-height,
        active: true,
        compliance-status: true
      }
    )
    
    ;; Map owner to truck
    (map-set owner-trucks
      { owner: caller }
      { truck-id: new-truck-id }
    )
    
    ;; Increment nonce
    (var-set truck-id-nonce new-truck-id)
    
    (ok new-truck-id)
  )
)

;; Apply for location permit
(define-public (apply-permit (truck-id uint) (location (string-ascii 200)) (duration-days uint))
  (let
    (
      (new-permit-id (+ (var-get permit-id-nonce) u1))
      (caller tx-sender)
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
      (expires-at (+ stacks-block-height (* duration-days u144))) ;; Assuming ~144 blocks per day
    )
    ;; Verify ownership
    (asserts! (is-eq caller (get owner truck-data)) err-unauthorized)
    
    ;; Verify truck is active and compliant
    (asserts! (get active truck-data) err-invalid-input)
    (asserts! (get compliance-status truck-data) err-inspection-failed)
    
    ;; Create permit record
    (map-set permits
      { permit-id: new-permit-id }
      {
        truck-id: truck-id,
        location: location,
        issued-at: stacks-block-height,
        expires-at: expires-at,
        approved: false,
        active: true
      }
    )
    
    ;; Increment nonce
    (var-set permit-id-nonce new-permit-id)
    
    (ok new-permit-id)
  )
)

;; Approve permit (contract owner only)
(define-public (approve-permit (permit-id uint))
  (let
    (
      (permit-data (unwrap! (get-permit permit-id) err-not-found))
    )
    ;; Only contract owner can approve
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    ;; Update permit to approved
    (map-set permits
      { permit-id: permit-id }
      (merge permit-data { approved: true })
    )
    
    (ok true)
  )
)

;; Schedule health inspection
(define-public (schedule-inspection (truck-id uint) (permit-id uint) (scheduled-date uint))
  (let
    (
      (new-inspection-id (+ (var-get inspection-id-nonce) u1))
      (caller tx-sender)
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
      (permit-data (unwrap! (get-permit permit-id) err-not-found))
    )
    ;; Verify ownership or contract owner
    (asserts!
      (or
        (is-eq caller (get owner truck-data))
        (is-eq caller contract-owner)
      )
      err-unauthorized
    )
    
    ;; Verify permit belongs to truck
    (asserts! (is-eq (get truck-id permit-data) truck-id) err-invalid-input)
    
    ;; Create inspection record
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        truck-id: truck-id,
        permit-id: permit-id,
        inspector: contract-owner,
        scheduled-date: scheduled-date,
        completed: false,
        passed: false,
        violations: "",
        inspection-date: u0
      }
    )
    
    ;; Increment nonce
    (var-set inspection-id-nonce new-inspection-id)
    
    (ok new-inspection-id)
  )
)

;; Record inspection results (inspector only)
(define-public (record-inspection (inspection-id uint) (passed bool) (violations (string-ascii 500)))
  (let
    (
      (inspection-data (unwrap! (get-inspection inspection-id) err-not-found))
      (truck-data (unwrap! (get-truck (get truck-id inspection-data)) err-not-found))
    )
    ;; Only contract owner (inspector) can record
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    ;; Update inspection record
    (map-set inspections
      { inspection-id: inspection-id }
      (merge inspection-data
        {
          completed: true,
          passed: passed,
          violations: violations,
          inspection-date: stacks-block-height
        }
      )
    )
    
    ;; Update truck compliance status
    (map-set food-trucks
      { truck-id: (get truck-id inspection-data) }
      (merge truck-data { compliance-status: passed })
    )
    
    (ok true)
  )
)

;; Schedule route
(define-public (schedule-route (truck-id uint) (date uint) (start-time uint) (end-time uint) (location (string-ascii 200)) (permit-id uint))
  (let
    (
      (new-route-id (+ (var-get route-id-nonce) u1))
      (caller tx-sender)
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq caller (get owner truck-data)) err-unauthorized)
    
    ;; Verify permit is valid
    (asserts! (is-permit-valid permit-id) err-not-approved)
    
    ;; Verify truck is compliant
    (asserts! (check-compliance truck-id) err-inspection-failed)
    
    ;; Create route record
    (map-set routes
      { route-id: new-route-id }
      {
        truck-id: truck-id,
        date: date,
        start-time: start-time,
        end-time: end-time,
        location: location,
        permit-id: permit-id,
        confirmed: true
      }
    )
    
    ;; Increment nonce
    (var-set route-id-nonce new-route-id)
    
    (ok new-route-id)
  )
)

;; Book event
(define-public (book-event (truck-id uint) (event-name (string-ascii 200)) (event-date uint) (location (string-ascii 200)) (fee uint))
  (let
    (
      (new-event-id (+ (var-get event-id-nonce) u1))
      (caller tx-sender)
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq caller (get owner truck-data)) err-unauthorized)
    
    ;; Verify truck is compliant
    (asserts! (check-compliance truck-id) err-inspection-failed)
    
    ;; Create event booking
    (map-set events
      { event-id: new-event-id }
      {
        truck-id: truck-id,
        event-name: event-name,
        event-date: event-date,
        location: location,
        fee: fee,
        paid: false,
        confirmed: false
      }
    )
    
    ;; Increment nonce
    (var-set event-id-nonce new-event-id)
    
    (ok new-event-id)
  )
)

;; Mark event payment as complete
(define-public (pay-event-fee (event-id uint))
  (let
    (
      (event-data (unwrap! (get-event event-id) err-not-found))
      (truck-data (unwrap! (get-truck (get truck-id event-data)) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner truck-data)) err-unauthorized)
    
    ;; Update event payment status
    (map-set events
      { event-id: event-id }
      (merge event-data { paid: true })
    )
    
    (ok true)
  )
)

;; Confirm event participation (organizer/contract owner)
(define-public (confirm-event (event-id uint))
  (let
    (
      (event-data (unwrap! (get-event event-id) err-not-found))
    )
    ;; Only contract owner can confirm
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    ;; Verify payment received
    (asserts! (get paid event-data) err-invalid-input)
    
    ;; Update event confirmation
    (map-set events
      { event-id: event-id }
      (merge event-data { confirmed: true })
    )
    
    (ok true)
  )
)

;; Deactivate truck
(define-public (deactivate-truck (truck-id uint))
  (let
    (
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner truck-data)) err-unauthorized)
    
    ;; Deactivate truck
    (map-set food-trucks
      { truck-id: truck-id }
      (merge truck-data { active: false })
    )
    
    (ok true)
  )
)

;; Reactivate truck
(define-public (reactivate-truck (truck-id uint))
  (let
    (
      (truck-data (unwrap! (get-truck truck-id) err-not-found))
    )
    ;; Verify ownership
    (asserts! (is-eq tx-sender (get owner truck-data)) err-unauthorized)
    
    ;; Verify compliance
    (asserts! (get compliance-status truck-data) err-inspection-failed)
    
    ;; Reactivate truck
    (map-set food-trucks
      { truck-id: truck-id }
      (merge truck-data { active: true })
    )
    
    (ok true)
  )
)

;; title: food-truck-permit-manager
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

