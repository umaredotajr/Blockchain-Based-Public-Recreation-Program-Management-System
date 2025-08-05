;; Community Center Class Scheduling Contract
;; Manages fitness classes, art programs, and educational workshops

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CLASS-NOT-FOUND (err u200))
(define-constant ERR-PARTICIPANT-NOT-FOUND (err u201))
(define-constant ERR-CLASS-FULL (err u202))
(define-constant ERR-TIME-CONFLICT (err u203))
(define-constant ERR-ALREADY-ENROLLED (err u204))
(define-constant ERR-INVALID-TIME (err u205))

;; Data Variables
(define-data-var next-class-id uint u1)
(define-data-var next-participant-id uint u1)
(define-data-var next-session-id uint u1)

;; Data Maps
(define-map classes
  uint
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    instructor: principal,
    description: (string-ascii 500),
    max-participants: uint,
    current-participants: uint,
    duration-minutes: uint,
    room: (string-ascii 50),
    equipment-needed: (string-ascii 200),
    fee: uint,
    active: bool
  }
)

(define-map class-sessions
  uint
  {
    class-id: uint,
    start-time: uint,
    end-time: uint,
    date: uint,
    status: (string-ascii 20),
    actual-attendance: uint
  }
)

(define-map participants
  uint
  {
    name: (string-ascii 50),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    address: principal,
    membership-type: (string-ascii 30),
    active: bool
  }
)

(define-map class-enrollments
  {class-id: uint, participant-id: uint}
  {
    enrollment-date: uint,
    payment-status: bool,
    sessions-attended: uint,
    notes: (string-ascii 200)
  }
)

(define-map room-schedule
  {room: (string-ascii 50), date: uint, time-slot: uint}
  {
    class-id: uint,
    reserved: bool
  }
)

;; Admin Functions
(define-public (create-class
  (name (string-ascii 100))
  (category (string-ascii 50))
  (instructor principal)
  (description (string-ascii 500))
  (max-participants uint)
  (duration-minutes uint)
  (room (string-ascii 50))
  (equipment-needed (string-ascii 200))
  (fee uint)
)
  (let
    (
      (class-id (var-get next-class-id))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> duration-minutes u0) ERR-INVALID-TIME)
    (asserts! (> max-participants u0) (err u300))

    (map-set classes class-id
      {
        name: name,
        category: category,
        instructor: instructor,
        description: description,
        max-participants: max-participants,
        current-participants: u0,
        duration-minutes: duration-minutes,
        room: room,
        equipment-needed: equipment-needed,
        fee: fee,
        active: true
      }
    )
    (var-set next-class-id (+ class-id u1))
    (ok class-id)
  )
)

(define-public (schedule-session (class-id uint) (start-time uint) (date uint))
  (let
    (
      (session-id (var-get next-session-id))
      (class-info (unwrap! (map-get? classes class-id) ERR-CLASS-NOT-FOUND))
      (end-time (+ start-time (get duration-minutes class-info)))
      (time-slot (/ start-time u3600))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get active class-info) (err u301))
    (asserts! (is-none (map-get? room-schedule {room: (get room class-info), date: date, time-slot: time-slot})) ERR-TIME-CONFLICT)

    (map-set class-sessions session-id
      {
        class-id: class-id,
        start-time: start-time,
        end-time: end-time,
        date: date,
        status: "scheduled",
        actual-attendance: u0
      }
    )

    (map-set room-schedule
      {room: (get room class-info), date: date, time-slot: time-slot}
      {
        class-id: class-id,
        reserved: true
      }
    )

    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; Participant Management
(define-public (register-participant
  (name (string-ascii 50))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (membership-type (string-ascii 30))
)
  (let
    (
      (participant-id (var-get next-participant-id))
    )
    (map-set participants participant-id
      {
        name: name,
        email: email,
        phone: phone,
        address: tx-sender,
        membership-type: membership-type,
        active: true
      }
    )
    (var-set next-participant-id (+ participant-id u1))
    (ok participant-id)
  )
)

(define-public (enroll-in-class (class-id uint) (participant-id uint))
  (let
    (
      (class-info (unwrap! (map-get? classes class-id) ERR-CLASS-NOT-FOUND))
      (participant (unwrap! (map-get? participants participant-id) ERR-PARTICIPANT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get address participant)) ERR-NOT-AUTHORIZED)
    (asserts! (get active class-info) (err u302))
    (asserts! (< (get current-participants class-info) (get max-participants class-info)) ERR-CLASS-FULL)
    (asserts! (is-none (map-get? class-enrollments {class-id: class-id, participant-id: participant-id})) ERR-ALREADY-ENROLLED)

    (map-set class-enrollments
      {class-id: class-id, participant-id: participant-id}
      {
        enrollment-date: block-height,
        payment-status: false,
        sessions-attended: u0,
        notes: ""
      }
    )

    (map-set classes class-id
      (merge class-info {current-participants: (+ (get current-participants class-info) u1)})
    )
    (ok true)
  )
)

(define-public (process-class-payment (class-id uint) (participant-id uint))
  (let
    (
      (enrollment (unwrap! (map-get? class-enrollments {class-id: class-id, participant-id: participant-id}) (err u303)))
      (participant (unwrap! (map-get? participants participant-id) ERR-PARTICIPANT-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get address participant)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get payment-status enrollment)) (err u304))

    (map-set class-enrollments
      {class-id: class-id, participant-id: participant-id}
      (merge enrollment {payment-status: true})
    )
    (ok true)
  )
)

(define-public (record-attendance (session-id uint) (participant-id uint))
  (let
    (
      (session (unwrap! (map-get? class-sessions session-id) (err u305)))
      (class-info (unwrap! (map-get? classes (get class-id session)) ERR-CLASS-NOT-FOUND))
      (enrollment (unwrap! (map-get? class-enrollments {class-id: (get class-id session), participant-id: participant-id}) (err u303)))
    )
    (asserts! (is-eq tx-sender (get instructor class-info)) ERR-NOT-AUTHORIZED)
    (asserts! (get payment-status enrollment) (err u306))

    (map-set class-enrollments
      {class-id: (get class-id session), participant-id: participant-id}
      (merge enrollment {sessions-attended: (+ (get sessions-attended enrollment) u1)})
    )

    (map-set class-sessions session-id
      (merge session {actual-attendance: (+ (get actual-attendance session) u1)})
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-class (class-id uint))
  (map-get? classes class-id)
)

(define-read-only (get-session (session-id uint))
  (map-get? class-sessions session-id)
)

(define-read-only (get-participant (participant-id uint))
  (map-get? participants participant-id)
)

(define-read-only (get-enrollment (class-id uint) (participant-id uint))
  (map-get? class-enrollments {class-id: class-id, participant-id: participant-id})
)

(define-read-only (check-room-availability (room (string-ascii 50)) (date uint) (time-slot uint))
  (is-none (map-get? room-schedule {room: room, date: date, time-slot: time-slot}))
)

(define-read-only (get-center-stats)
  {
    total-classes: (- (var-get next-class-id) u1),
    total-participants: (- (var-get next-participant-id) u1),
    total-sessions: (- (var-get next-session-id) u1)
  }
)
