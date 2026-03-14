;; title: flying_school_registry
;; version: 1.0.0
;; summary: Smart contract for Flying School Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)
(define-constant CONTRACT-OWNER tx-sender)

(define-map schools
  { id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    location: (string-ascii 100),
    established-year: uint,
    created-at: uint,
    is-active: bool,
    student-count: uint
  }
)

(define-map instructors
  { instructor-id: uint }
  {
    name: (string-ascii 100),
    school-id: uint,
    license-number: (string-ascii 50),
    flight-hours: uint,
    certifications: (string-ascii 200),
    joined-at: uint,
    is-active: bool
  }
)

(define-map aircraft
  { aircraft-id: uint }
  {
    school-id: uint,
    registration: (string-ascii 20),
    aircraft-type: (string-ascii 50),
    flight-hours: uint,
    last-maintenance: uint,
    is-operational: bool
  }
)

(define-data-var school-counter uint u0)
(define-data-var instructor-counter uint u0)
(define-data-var aircraft-counter uint u0)

(define-public (register-school (name (string-ascii 100)) (location (string-ascii 100)) (established-year uint))
  (let ((school-id (+ (var-get school-counter) u1)))
    (map-set schools
      { id: school-id }
      {
        name: name,
        owner: tx-sender,
        location: location,
        established-year: established-year,
        created-at: burn-block-height,
        is-active: true,
        student-count: u0
      }
    )
    (var-set school-counter school-id)
    (ok school-id)
  )
)

(define-public (add-instructor (school-id uint) (name (string-ascii 100)) (license-number (string-ascii 50)) (flight-hours uint) (certifications (string-ascii 200)))
  (let ((instructor-id (+ (var-get instructor-counter) u1)) (school (map-get? schools { id: school-id })))
    (match school
      school-data
        (if (is-eq (get owner school-data) tx-sender)
          (begin
            (map-set instructors
              { instructor-id: instructor-id }
              {
                name: name,
                school-id: school-id,
                license-number: license-number,
                flight-hours: flight-hours,
                certifications: certifications,
                joined-at: burn-block-height,
                is-active: true
              }
            )
            (var-set instructor-counter instructor-id)
            (ok instructor-id)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (register-aircraft (school-id uint) (registration (string-ascii 20)) (aircraft-type (string-ascii 50)))
  (let ((aircraft-id (+ (var-get aircraft-counter) u1)) (school (map-get? schools { id: school-id })))
    (match school
      school-data
        (if (is-eq (get owner school-data) tx-sender)
          (begin
            (map-set aircraft
              { aircraft-id: aircraft-id }
              {
                school-id: school-id,
                registration: registration,
                aircraft-type: aircraft-type,
                flight-hours: u0,
                last-maintenance: burn-block-height,
                is-operational: true
              }
            )
            (var-set aircraft-counter aircraft-id)
            (ok aircraft-id)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-student-count (school-id uint) (new-count uint))
  (let ((school (map-get? schools { id: school-id })))
    (match school
      school-data
        (if (is-eq (get owner school-data) tx-sender)
          (begin
            (map-set schools
              { id: school-id }
              (merge school-data { student-count: new-count })
            )
            (ok true)
          )
          (err ERR-UNAUTHORIZED)
        )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-school (school-id uint))
  (map-get? schools { id: school-id })
)

(define-read-only (get-instructor (instructor-id uint))
  (map-get? instructors { instructor-id: instructor-id })
)

(define-read-only (get-aircraft (aircraft-id uint))
  (map-get? aircraft { aircraft-id: aircraft-id })
)
