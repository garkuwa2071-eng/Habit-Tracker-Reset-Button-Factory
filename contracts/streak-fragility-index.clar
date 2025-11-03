;; title: streak-fragility-index
;; version: 1.0.0
;; summary: Models how a single missed day collapses a 27-day habit run
;; description: This contract tracks habit streaks, calculates fragility scores,
;;              and analyzes the psychological impact of breaking streaks.

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-streak (err u101))
(define-constant err-streak-not-found (err u102))
(define-constant err-already-logged-today (err u103))
(define-constant err-invalid-date (err u104))
(define-constant err-negative-value (err u105))

;; Fragility calculation constants
(define-constant base-fragility u100)
(define-constant fragility-multiplier u10)
(define-constant max-fragility-score u1000)

;; data vars
;;
(define-data-var total-streaks-created uint u0)
(define-data-var total-streaks-broken uint u0)
(define-data-var longest-streak-ever uint u0)
(define-data-var total-habit-completions uint u0)

;; data maps
;;

;; Map to store individual user streaks
(define-map user-streaks
  { user: principal }
  {
    current-streak: uint,
    longest-streak: uint,
    last-completion-day: uint,
    total-completions: uint,
    total-breaks: uint,
    fragility-score: uint
  }
)

;; Map to store streak break history
(define-map streak-breaks
  { user: principal, break-id: uint }
  {
    streak-length-at-break: uint,
    break-day: uint,
    recovery-time: uint,
    fragility-at-break: uint
  }
)

;; Map to track daily completions
(define-map daily-completions
  { user: principal, day: uint }
  { completed: bool }
)

;; Map for break counter per user
(define-map user-break-counter
  { user: principal }
  { count: uint }
)

;; public functions
;;

;; Initialize a streak for a user
(define-public (start-streak)
  (let
    (
      (user tx-sender)
      (existing-streak (map-get? user-streaks { user: user }))
    )
    (match existing-streak
      streak-data
        (ok false) ;; Streak already exists
      (begin
        (map-set user-streaks
          { user: user }
          {
            current-streak: u0,
            longest-streak: u0,
            last-completion-day: u0,
            total-completions: u0,
            total-breaks: u0,
            fragility-score: u0
          }
        )
        (map-set user-break-counter { user: user } { count: u0 })
        (var-set total-streaks-created (+ (var-get total-streaks-created) u1))
        (ok true)
      )
    )
  )
)

;; Log a habit completion for today
(define-public (log-completion (day uint))
  (let
    (
      (user tx-sender)
      (streak-data (unwrap! (map-get? user-streaks { user: user }) err-streak-not-found))
      (last-day (get last-completion-day streak-data))
      (current-streak (get current-streak streak-data))
      (already-completed (default-to false (get completed (map-get? daily-completions { user: user, day: day }))))
    )
    (asserts! (> day u0) err-invalid-date)
    (asserts! (not already-completed) err-already-logged-today)
    
    ;; Check if streak continues or breaks
    (if (or (is-eq last-day u0) (is-eq day (+ last-day u1)))
      ;; Streak continues
      (let
        (
          (new-streak (+ current-streak u1))
          (new-fragility (calculate-fragility new-streak))
          (longest (get longest-streak streak-data))
        )
        (map-set daily-completions { user: user, day: day } { completed: true })
        (map-set user-streaks
          { user: user }
          (merge streak-data {
            current-streak: new-streak,
            longest-streak: (if (> new-streak longest) new-streak longest),
            last-completion-day: day,
            total-completions: (+ (get total-completions streak-data) u1),
            fragility-score: new-fragility
          })
        )
        (var-set total-habit-completions (+ (var-get total-habit-completions) u1))
        (if (> new-streak (var-get longest-streak-ever))
          (var-set longest-streak-ever new-streak)
          false
        )
        (ok new-streak)
      )
      ;; Streak breaks
      (begin
        (unwrap-panic (record-streak-break user current-streak day (get fragility-score streak-data)))
        (map-set daily-completions { user: user, day: day } { completed: true })
        (map-set user-streaks
          { user: user }
          (merge streak-data {
            current-streak: u1,
            last-completion-day: day,
            total-completions: (+ (get total-completions streak-data) u1),
            total-breaks: (+ (get total-breaks streak-data) u1),
            fragility-score: base-fragility
          })
        )
        (var-set total-streaks-broken (+ (var-get total-streaks-broken) u1))
        (var-set total-habit-completions (+ (var-get total-habit-completions) u1))
        (ok u1)
      )
    )
  )
)

;; Update recovery time after a break
(define-public (update-recovery-time (break-id uint) (recovery-days uint))
  (let
    (
      (user tx-sender)
      (break-data (unwrap! (map-get? streak-breaks { user: user, break-id: break-id }) err-streak-not-found))
    )
    (map-set streak-breaks
      { user: user, break-id: break-id }
      (merge break-data { recovery-time: recovery-days })
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get user's current streak data
(define-read-only (get-user-streak (user principal))
  (map-get? user-streaks { user: user })
)

;; Get specific break data
(define-read-only (get-break-data (user principal) (break-id uint))
  (map-get? streak-breaks { user: user, break-id: break-id })
)

;; Calculate fragility score based on streak length
(define-read-only (calculate-fragility (streak-length uint))
  (let
    (
      (calculated-fragility (+ base-fragility (* streak-length fragility-multiplier)))
    )
    (if (> calculated-fragility max-fragility-score)
      max-fragility-score
      calculated-fragility
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-streaks-created: (var-get total-streaks-created),
    total-streaks-broken: (var-get total-streaks-broken),
    longest-streak-ever: (var-get longest-streak-ever),
    total-completions: (var-get total-habit-completions),
    break-rate: (if (> (var-get total-streaks-created) u0)
                  (/ (* (var-get total-streaks-broken) u100) (var-get total-streaks-created))
                  u0)
  }
)

;; Get whether user completed habit on specific day
(define-read-only (get-daily-completion (user principal) (day uint))
  (default-to false (get completed (map-get? daily-completions { user: user, day: day })))
)

;; Calculate average recovery time for a user
(define-read-only (get-user-break-count (user principal))
  (default-to u0 (get count (map-get? user-break-counter { user: user })))
)

;; private functions
;;

;; Record a streak break
(define-private (record-streak-break (user principal) (streak-length uint) (break-day uint) (fragility uint))
  (let
    (
      (break-count (default-to u0 (get count (map-get? user-break-counter { user: user }))))
      (new-break-id break-count)
    )
    (map-set streak-breaks
      { user: user, break-id: new-break-id }
      {
        streak-length-at-break: streak-length,
        break-day: break-day,
        recovery-time: u0,
        fragility-at-break: fragility
      }
    )
    (map-set user-break-counter
      { user: user }
      { count: (+ break-count u1) }
    )
    (ok true)
  )
)
