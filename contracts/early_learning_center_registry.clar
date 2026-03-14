;; title: early_learning_center_registry
;; version: 1.0.0
;; summary: Smart contract for Early Learning Center Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var admin principal tx-sender)
(define-data-var center-counter uint u0)

(define-map centers
  { center-id: uint }
  {
    name: (string-ascii 100),
    owner: principal,
    capacity: uint,
    license-number: (string-ascii 50),
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint
  }
)

(define-map center-staff
  { center-id: uint, staff-id: uint }
  {
    name: (string-ascii 100),
    role: (string-ascii 30),
    certified: bool,
    joined-at: uint
  }
)

(define-read-only (get-center (center-id uint))
  (map-get? centers { center-id: center-id })
)

(define-read-only (get-staff (center-id uint) (staff-id uint))
  (map-get? center-staff { center-id: center-id, staff-id: staff-id })
)

(define-read-only (get-center-counter)
  (ok (var-get center-counter))
)

(define-public (register-center
  (name (string-ascii 100))
  (capacity uint)
  (license-number (string-ascii 50))
)
  (let
    (
      (new-id (+ (var-get center-counter) u1))
    )
    (if (> capacity u0)
      (begin
        (map-set centers
          { center-id: new-id }
          {
            name: name,
            owner: tx-sender,
            capacity: capacity,
            license-number: license-number,
            status: "active",
            created-at: burn-block-height,
            updated-at: burn-block-height
          }
        )
        (var-set center-counter new-id)
        (ok new-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (add-staff
  (center-id uint)
  (staff-id uint)
  (name (string-ascii 100))
  (role (string-ascii 30))
  (certified bool)
)
  (let
    (
      (center (map-get? centers { center-id: center-id }))
    )
    (match center
      found-center
      (if (is-eq (get owner found-center) tx-sender)
        (begin
          (map-set center-staff
            { center-id: center-id, staff-id: staff-id }
            {
              name: name,
              role: role,
              certified: certified,
              joined-at: burn-block-height
            }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-center-status
  (center-id uint)
  (new-status (string-ascii 20))
)
  (let
    (
      (center (map-get? centers { center-id: center-id }))
    )
    (match center
      found-center
      (if (is-eq (get owner found-center) tx-sender)
        (begin
          (map-set centers
            { center-id: center-id }
            (merge
              found-center
              { status: new-status, updated-at: burn-block-height }
            )
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (update-capacity
  (center-id uint)
  (new-capacity uint)
)
  (let
    (
      (center (map-get? centers { center-id: center-id }))
    )
    (match center
      found-center
      (if (is-eq (get owner found-center) tx-sender)
        (if (> new-capacity u0)
          (begin
            (map-set centers
              { center-id: center-id }
              (merge
                found-center
                { capacity: new-capacity, updated-at: burn-block-height }
              )
            )
            (ok true)
          )
          (err ERR-INVALID-INPUT)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)
