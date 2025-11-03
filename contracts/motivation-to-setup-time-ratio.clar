;; title: motivation-to-setup-time-ratio
;; version: 1.0.0
;; summary: Quantifies time spent choosing colors vs doing habits
;; description: This contract measures the ratio between setup/planning time
;;              and actual habit execution time, exposing the productivity paradox.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-time (err u201))
(define-constant err-session-not-found (err u202))
(define-constant err-user-not-found (err u203))
(define-constant err-zero-division (err u204))
(define-constant err-negative-value (err u205))

;; Time tracking constants (in minutes)
(define-constant min-time-value u1)
(define-constant max-time-value u10000)
(define-constant ratio-multiplier u100) ;; For percentage calculations

;; data vars
;;
(define-data-var total-users uint u0)
(define-data-var global-setup-time uint u0)
(define-data-var global-execution-time uint u0)
(define-data-var total-sessions uint u0)

;; data maps
;;

;; Map to store user's cumulative time data
(define-map user-time-data
  { user: principal }
  {
    total-setup-time: uint,
    total-execution-time: uint,
    session-count: uint,
    avg-ratio: uint,
    best-ratio: uint,
    worst-ratio: uint,
    last-session-id: uint
  }
)

;; Map to store individual sessions
(define-map time-sessions
  { user: principal, session-id: uint }
  {
    setup-time: uint,
    execution-time: uint,
    ratio: uint,
    session-date: uint,
    session-type: (string-ascii 50),
    productivity-score: uint
  }
)

;; Map to track setup activities breakdown
(define-map setup-breakdown
  { user: principal, session-id: uint }
  {
    color-selection-time: uint,
    layout-design-time: uint,
    feature-configuration-time: uint,
    other-setup-time: uint
  }
)

;; Map for user session counter
(define-map user-session-counter
  { user: principal }
  { count: uint }
)

;; Map to track milestones
(define-map user-milestones
  { user: principal }
  {
    reached-1to1-ratio: bool,
    reached-healthy-ratio: bool,
    consecutive-good-sessions: uint
  }
)

;; public functions
;;

;; Initialize user tracking
(define-public (initialize-user)
  (let
    (
      (user tx-sender)
      (existing-data (map-get? user-time-data { user: user }))
    )
    (match existing-data
      data
        (ok false) ;; User already initialized
      (begin
        (map-set user-time-data
          { user: user }
          {
            total-setup-time: u0,
            total-execution-time: u0,
            session-count: u0,
            avg-ratio: u0,
            best-ratio: u0,
            worst-ratio: u0,
            last-session-id: u0
          }
        )
        (map-set user-session-counter { user: user } { count: u0 })
        (map-set user-milestones
          { user: user }
          {
            reached-1to1-ratio: false,
            reached-healthy-ratio: false,
            consecutive-good-sessions: u0
          }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
      )
    )
  )
)

;; Log a complete time session
(define-public (log-session (setup-time uint) (execution-time uint) (session-type (string-ascii 50)))
  (let
    (
      (user tx-sender)
      (user-data (unwrap! (map-get? user-time-data { user: user }) err-user-not-found))
      (session-count (default-to u0 (get count (map-get? user-session-counter { user: user }))))
      (ratio (calculate-ratio setup-time execution-time))
      (productivity (calculate-productivity-score setup-time execution-time))
    )
    ;; Validate inputs
    (asserts! (>= setup-time min-time-value) err-invalid-time)
    (asserts! (>= execution-time min-time-value) err-invalid-time)
    (asserts! (<= setup-time max-time-value) err-invalid-time)
    (asserts! (<= execution-time max-time-value) err-invalid-time)
    
    ;; Store session data
    (map-set time-sessions
      { user: user, session-id: session-count }
      {
        setup-time: setup-time,
        execution-time: execution-time,
        ratio: ratio,
        session-date: stacks-block-height,
        session-type: session-type,
        productivity-score: productivity
      }
    )
    
    ;; Update user cumulative data
    (let
      (
        (new-total-setup (+ (get total-setup-time user-data) setup-time))
        (new-total-execution (+ (get total-execution-time user-data) execution-time))
        (new-session-count (+ (get session-count user-data) u1))
        (new-avg-ratio (calculate-ratio new-total-setup new-total-execution))
        (current-best (get best-ratio user-data))
        (current-worst (get worst-ratio user-data))
      )
      (map-set user-time-data
        { user: user }
        (merge user-data {
          total-setup-time: new-total-setup,
          total-execution-time: new-total-execution,
          session-count: new-session-count,
          avg-ratio: new-avg-ratio,
          best-ratio: (if (or (is-eq current-best u0) (< ratio current-best)) ratio current-best),
          worst-ratio: (if (> ratio current-worst) ratio current-worst),
          last-session-id: session-count
        })
      )
    )
    
    ;; Update session counter
    (map-set user-session-counter
      { user: user }
      { count: (+ session-count u1) }
    )
    
    ;; Update global stats
    (var-set global-setup-time (+ (var-get global-setup-time) setup-time))
    (var-set global-execution-time (+ (var-get global-execution-time) execution-time))
    (var-set total-sessions (+ (var-get total-sessions) u1))
    
    ;; Check and update milestones
    (unwrap-panic (check-milestones user ratio))
    
    (ok session-count)
  )
)

;; Log detailed setup breakdown
(define-public (log-setup-breakdown 
    (session-id uint)
    (color-time uint)
    (layout-time uint)
    (config-time uint)
    (other-time uint))
  (let
    (
      (user tx-sender)
    )
    (map-set setup-breakdown
      { user: user, session-id: session-id }
      {
        color-selection-time: color-time,
        layout-design-time: layout-time,
        feature-configuration-time: config-time,
        other-setup-time: other-time
      }
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get user's cumulative time data
(define-read-only (get-user-data (user principal))
  (map-get? user-time-data { user: user })
)

;; Get specific session data
(define-read-only (get-session-data (user principal) (session-id uint))
  (map-get? time-sessions { user: user, session-id: session-id })
)

;; Get setup breakdown for a session
(define-read-only (get-setup-breakdown (user principal) (session-id uint))
  (map-get? setup-breakdown { user: user, session-id: session-id })
)

;; Calculate ratio (setup time / execution time * 100)
(define-read-only (calculate-ratio (setup-time uint) (execution-time uint))
  (if (is-eq execution-time u0)
    u0
    (/ (* setup-time ratio-multiplier) execution-time)
  )
)

;; Calculate productivity score (execution time / total time * 100)
(define-read-only (calculate-productivity-score (setup-time uint) (execution-time uint))
  (let
    (
      (total-time (+ setup-time execution-time))
    )
    (if (is-eq total-time u0)
      u0
      (/ (* execution-time ratio-multiplier) total-time)
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-users: (var-get total-users),
    global-setup-time: (var-get global-setup-time),
    global-execution-time: (var-get global-execution-time),
    total-sessions: (var-get total-sessions),
    global-ratio: (calculate-ratio (var-get global-setup-time) (var-get global-execution-time)),
    avg-productivity: (calculate-productivity-score (var-get global-setup-time) (var-get global-execution-time))
  }
)

;; Get user milestones
(define-read-only (get-user-milestones (user principal))
  (map-get? user-milestones { user: user })
)

;; Interpret ratio (lower is better)
(define-read-only (interpret-ratio (ratio uint))
  (if (<= ratio u50)
    "Excellent: More doing than planning"
    (if (<= ratio u100)
      "Good: Balanced approach"
      (if (<= ratio u200)
        "Fair: Slightly too much planning"
        "Poor: Planning paralysis detected"
      )
    )
  )
)

;; Get user session count
(define-read-only (get-user-session-count (user principal))
  (default-to u0 (get count (map-get? user-session-counter { user: user })))
)

;; private functions
;;

;; Check and update milestones
(define-private (check-milestones (user principal) (ratio uint))
  (let
    (
      (milestones (default-to 
        { reached-1to1-ratio: false, reached-healthy-ratio: false, consecutive-good-sessions: u0 }
        (map-get? user-milestones { user: user })
      ))
      (is-good-session (<= ratio u100))
    )
    (map-set user-milestones
      { user: user }
      {
        reached-1to1-ratio: (or (get reached-1to1-ratio milestones) (<= ratio u100)),
        reached-healthy-ratio: (or (get reached-healthy-ratio milestones) (<= ratio u50)),
        consecutive-good-sessions: (if is-good-session 
                                     (+ (get consecutive-good-sessions milestones) u1)
                                     u0)
      }
    )
    (ok true)
  )
)
