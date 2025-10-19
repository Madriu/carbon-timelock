;; title: carbon-timelock
;; version: 1.0.0
;; summary: Time-locked carbon credits for long-term climate commitments
;; description: This contract enables organizations and individuals to lock carbon credits
;;              for specified time periods, demonstrating long-term commitment to climate action.

;; traits
;;

;; token definitions
;; Define a fungible token for carbon credits
(define-fungible-token carbon-credit)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-timelock-not-expired (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invalid-unlock-height (err u105))
(define-constant err-no-timelock-found (err u106))
(define-constant err-already-unlocked (err u107))

;; Minimum lock period (in blocks, ~1 day with 10 min blocks)
(define-constant min-lock-period u144)

;; data vars
;;
(define-data-var total-locked uint u0)
(define-data-var next-timelock-id uint u0)

;; data maps
;;
;; Map to store timelock information
(define-map timelocks
    { timelock-id: uint }
    {
        owner: principal,
        amount: uint,
        unlock-height: uint,
        locked-at: uint,
        unlocked: bool,
        purpose: (string-ascii 256)
    }
)

;; Map to track user's timelock IDs
(define-map user-timelocks
    { user: principal, index: uint }
    { timelock-id: uint }
)

;; Track how many timelocks each user has
(define-map user-timelock-count
    { user: principal }
    { count: uint }
)

;; public functions
;;

;; Mint new carbon credits (only contract owner can mint)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (ft-mint? carbon-credit amount recipient)
    )
)

;; Lock carbon credits for a specified period
(define-public (lock-credits (amount uint) (unlock-height uint) (purpose (string-ascii 256)))
    (let
        (
            (timelock-id (var-get next-timelock-id))
            (user-count (default-to u0 (get count (map-get? user-timelock-count { user: tx-sender }))))
        )
        ;; Validate inputs
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (> unlock-height stacks-block-height) err-invalid-unlock-height)
        (asserts! (>= (- unlock-height stacks-block-height) min-lock-period) err-invalid-unlock-height)

        ;; Transfer tokens from user to contract
        (try! (ft-transfer? carbon-credit amount tx-sender (as-contract tx-sender)))

        ;; Create timelock record
        (map-set timelocks
            { timelock-id: timelock-id }
            {
                owner: tx-sender,
                amount: amount,
                unlock-height: unlock-height,
                locked-at: stacks-block-height,
                unlocked: false,
                purpose: purpose
            }
        )

        ;; Update user's timelock index
        (map-set user-timelocks
            { user: tx-sender, index: user-count }
            { timelock-id: timelock-id }
        )

        ;; Update user timelock count
        (map-set user-timelock-count
            { user: tx-sender }
            { count: (+ user-count u1) }
        )

        ;; Update global state
        (var-set total-locked (+ (var-get total-locked) amount))
        (var-set next-timelock-id (+ timelock-id u1))

        (ok timelock-id)
    )
)

;; Unlock carbon credits after the timelock period expires
(define-public (unlock-credits (timelock-id uint))
    (let
        (
            (timelock (unwrap! (map-get? timelocks { timelock-id: timelock-id }) err-no-timelock-found))
        )
        ;; Verify ownership and timelock status
        (asserts! (is-eq tx-sender (get owner timelock)) err-not-token-owner)
        (asserts! (not (get unlocked timelock)) err-already-unlocked)
        (asserts! (>= stacks-block-height (get unlock-height timelock)) err-timelock-not-expired)

        ;; Transfer tokens back to owner
        (try! (as-contract (ft-transfer? carbon-credit (get amount timelock) tx-sender (get owner timelock))))

        ;; Mark as unlocked
        (map-set timelocks
            { timelock-id: timelock-id }
            (merge timelock { unlocked: true })
        )

        ;; Update total locked
        (var-set total-locked (- (var-get total-locked) (get amount timelock)))

        (ok (get amount timelock))
    )
)

;; Transfer unlocked carbon credits to another user
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? carbon-credit amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; read only functions
;;

;; Get timelock details
(define-read-only (get-timelock (timelock-id uint))
    (map-get? timelocks { timelock-id: timelock-id })
)

;; Get user's timelock ID by index
(define-read-only (get-user-timelock (user principal) (index uint))
    (map-get? user-timelocks { user: user, index: index })
)

;; Get user's total number of timelocks
(define-read-only (get-user-timelock-count (user principal))
    (default-to u0 (get count (map-get? user-timelock-count { user: user })))
)

;; Get balance of carbon credits
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance carbon-credit account))
)

;; Get total supply of carbon credits
(define-read-only (get-total-supply)
    (ok (ft-get-supply carbon-credit))
)

;; Get total amount of locked credits
(define-read-only (get-total-locked)
    (ok (var-get total-locked))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Get name of the token
(define-read-only (get-name)
    (ok "Carbon Credit")
)

;; Get symbol of the token
(define-read-only (get-symbol)
    (ok "CARBON")
)

;; Get decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; Get token URI
(define-read-only (get-token-uri)
    (ok (some u"https://carbon-timelock.io/token-metadata"))
)

;; Check if a timelock is expired
(define-read-only (is-timelock-expired (timelock-id uint))
    (match (map-get? timelocks { timelock-id: timelock-id })
        timelock (ok (>= stacks-block-height (get unlock-height timelock)))
        err-no-timelock-found
    )
)

;; private functions
;;
