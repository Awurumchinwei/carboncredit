;; Carbon Credit - Decentralized Carbon Offset Marketplace
;; A production-ready smart contract for trading verified carbon credits

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u700))
(define-constant err-not-found (err u701))
(define-constant err-unauthorized (err u702))
(define-constant err-invalid-amount (err u703))
(define-constant err-insufficient-credits (err u704))
(define-constant err-not-verified (err u705))
(define-constant err-already-verified (err u706))
(define-constant err-already-retired (err u707))
(define-constant err-invalid-project (err u708))
(define-constant err-marketplace-closed (err u709))
(define-constant err-price-too-low (err u710))

;; Minimum credit price (0.1 STX per ton CO2)
(define-constant min-credit-price u100000)
(define-constant tons-precision u1000)

;; Data Variables
(define-data-var project-nonce uint u0)
(define-data-var listing-nonce uint u0)
(define-data-var total-projects uint u0)
(define-data-var total-credits-issued uint u0)
(define-data-var total-credits-retired uint u0)
(define-data-var total-volume uint u0)
(define-data-var verifier-count uint u0)

;; Carbon Project Structure
(define-map projects
    uint
    {
        developer: principal,
        name: (string-utf8 100),
        description: (string-utf8 500),
        location: (string-utf8 100),
        project-type: (string-ascii 30),
        total-credits: uint,
        credits-issued: uint,
        credits-retired: uint,
        verification-standard: (string-ascii 50),
        is-verified: bool,
        verifier: (optional principal),
        created-at: uint,
        verified-at: (optional uint)
    }
)

;; Credit Balance per holder per project
(define-map credit-balances
    { project-id: uint, holder: principal }
    uint
)

;; Marketplace Listings
(define-map listings
    uint
    {
        seller: principal,
        project-id: uint,
        amount: uint,
        price-per-credit: uint,
        total-price: uint,
        is-active: bool,
        created-at: uint,
        sold-at: (optional uint)
    }
)

;; Retired Credits (for offset claims)
(define-map retirements
    uint
    {
        project-id: uint,
        amount: uint,
        retired-by: principal,
        retired-at: uint,
        reason: (string-utf8 200)
    }
)

(define-data-var retirement-nonce uint u0)

;; Authorized Verifiers
(define-map verifiers
    principal
    {
        name: (string-utf8 100),
        accreditation: (string-utf8 200),
        projects-verified: uint,
        is-active: bool,
        added-at: uint
    }
)

;; Project Statistics
(define-map project-stats
    uint
    {
        total-holders: uint,
        total-trades: uint,
        volume-traded: uint,
        average-price: uint,
        last-sale-price: uint
    }
)

;; Holder tracking per project
(define-map project-holders
    { project-id: uint, holder: principal }
    bool
)

;; Read-Only Functions

(define-read-only (get-project (project-id uint))
    (ok (map-get? projects project-id))
)

(define-read-only (get-credit-balance (project-id uint) (holder principal))
    (ok (default-to u0 (map-get? credit-balances { project-id: project-id, holder: holder })))
)

(define-read-only (get-listing (listing-id uint))
    (ok (map-get? listings listing-id))
)

(define-read-only (get-retirement (retirement-id uint))
    (ok (map-get? retirements retirement-id))
)

(define-read-only (get-verifier (verifier principal))
    (ok (map-get? verifiers verifier))
)

(define-read-only (get-project-stats (project-id uint))
    (ok (map-get? project-stats project-id))
)

(define-read-only (get-platform-stats)
    (ok {
        total-projects: (var-get total-projects),
        total-credits-issued: (var-get total-credits-issued),
        total-credits-retired: (var-get total-credits-retired),
        total-volume: (var-get total-volume),
        verifier-count: (var-get verifier-count)
    })
)

(define-read-only (calculate-offset-impact (credits uint))
    (ok (/ credits tons-precision))
)

;; Private Helper Functions

(define-private (update-holder-status (project-id uint) (holder principal) (balance uint))
    (if (> balance u0)
        (if (default-to false (map-get? project-holders { project-id: project-id, holder: holder }))
            true
            (begin
                (map-set project-holders { project-id: project-id, holder: holder } true)
                (let (
                    (stats (default-to 
                        { total-holders: u0, total-trades: u0, volume-traded: u0, average-price: u0, last-sale-price: u0 }
                        (map-get? project-stats project-id)))
                )
                    (map-set project-stats project-id
                        (merge stats { total-holders: (+ (get total-holders stats) u1) })
                    )
                )
                true
            )
        )
        true
    )
)

;; Public Functions

;; Register a new carbon offset project
(define-public (register-project
    (name (string-utf8 100))
    (description (string-utf8 500))
    (location (string-utf8 100))
    (project-type (string-ascii 30))
    (total-credits uint)
    (verification-standard (string-ascii 50)))
    (let (
        (project-id (+ (var-get project-nonce) u1))
    )
        (asserts! (> (len name) u0) err-invalid-amount)
        (asserts! (> total-credits u0) err-invalid-amount)
        
        (map-set projects project-id {
            developer: tx-sender,
            name: name,
            description: description,
            location: location,
            project-type: project-type,
            total-credits: total-credits,
            credits-issued: u0,
            credits-retired: u0,
            verification-standard: verification-standard,
            is-verified: false,
            verifier: none,
            created-at: stacks-block-height,
            verified-at: none
        })
        
        (map-set project-stats project-id {
            total-holders: u0,
            total-trades: u0,
            volume-traded: u0,
            average-price: u0,
            last-sale-price: u0
        })
        
        (var-set project-nonce project-id)
        (var-set total-projects (+ (var-get total-projects) u1))
        
        (ok project-id)
    )
)

;; Add authorized verifier
(define-public (add-verifier
    (verifier principal)
    (name (string-utf8 100))
    (accreditation (string-utf8 200)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> (len name) u0) err-invalid-amount)
        
        (map-set verifiers verifier {
            name: name,
            accreditation: accreditation,
            projects-verified: u0,
            is-active: true,
            added-at: stacks-block-height
        })
        
        (var-set verifier-count (+ (var-get verifier-count) u1))
        
        (ok true)
    )
)

;; Verify a carbon project
(define-public (verify-project (project-id uint))
    (let (
        (project (unwrap! (map-get? projects project-id) err-not-found))
        (verifier-info (unwrap! (map-get? verifiers tx-sender) err-unauthorized))
    )
        (asserts! (get is-active verifier-info) err-unauthorized)
        (asserts! (not (get is-verified project)) err-already-verified)
        
        (map-set projects project-id
            (merge project {
                is-verified: true,
                verifier: (some tx-sender),
                verified-at: (some stacks-block-height)
            })
        )
        
        (map-set verifiers tx-sender
            (merge verifier-info {
                projects-verified: (+ (get projects-verified verifier-info) u1)
            })
        )
        
        (ok true)
    )
)

;; Issue credits to project developer after verification
(define-public (issue-credits (project-id uint) (amount uint))
    (let (
        (project (unwrap! (map-get? projects project-id) err-not-found))
        (current-balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: tx-sender })))
        (new-issued (+ (get credits-issued project) amount))
    )
        (asserts! (is-eq tx-sender (get developer project)) err-unauthorized)
        (asserts! (get is-verified project) err-not-verified)
        (asserts! (<= new-issued (get total-credits project)) err-invalid-amount)
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; Update project
        (map-set projects project-id
            (merge project { credits-issued: new-issued })
        )
        
        ;; Add credits to developer's balance
        (map-set credit-balances
            { project-id: project-id, holder: tx-sender }
            (+ current-balance amount)
        )
        
        ;; Update holder status
        (update-holder-status project-id tx-sender (+ current-balance amount))
        
        ;; Update global stats
        (var-set total-credits-issued (+ (var-get total-credits-issued) amount))
        
        (ok true)
    )
)

;; Create marketplace listing
(define-public (create-listing
    (project-id uint)
    (amount uint)
    (price-per-credit uint))
    (let (
        (listing-id (+ (var-get listing-nonce) u1))
        (project (unwrap! (map-get? projects project-id) err-not-found))
        (balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: tx-sender })))
        (total-price (* amount price-per-credit))
    )
        (asserts! (get is-verified project) err-not-verified)
        (asserts! (>= balance amount) err-insufficient-credits)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= price-per-credit min-credit-price) err-price-too-low)
        
        ;; Lock credits by reducing balance
        (map-set credit-balances
            { project-id: project-id, holder: tx-sender }
            (- balance amount)
        )
        
        ;; Create listing
        (map-set listings listing-id {
            seller: tx-sender,
            project-id: project-id,
            amount: amount,
            price-per-credit: price-per-credit,
            total-price: total-price,
            is-active: true,
            created-at: stacks-block-height,
            sold-at: none
        })
        
        (var-set listing-nonce listing-id)
        
        (ok listing-id)
    )
)

;; Purchase credits from marketplace
(define-public (purchase-listing (listing-id uint))
    (let (
        (listing (unwrap! (map-get? listings listing-id) err-not-found))
        (project-id (get project-id listing))
        (seller (get seller listing))
        (buyer tx-sender)
        (amount (get amount listing))
        (total-price (get total-price listing))
        (buyer-balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: buyer })))
        (stats (unwrap! (map-get? project-stats project-id) err-not-found))
    )
        (asserts! (get is-active listing) err-marketplace-closed)
        (asserts! (not (is-eq buyer seller)) err-unauthorized)
        
        ;; Transfer payment to seller
        (try! (stx-transfer? total-price buyer seller))
        
        ;; Transfer credits to buyer
        (map-set credit-balances
            { project-id: project-id, holder: buyer }
            (+ buyer-balance amount)
        )
        
        ;; Update listing status
        (map-set listings listing-id
            (merge listing {
                is-active: false,
                sold-at: (some stacks-block-height)
            })
        )
        
        ;; Update holder status
        (update-holder-status project-id buyer (+ buyer-balance amount))
        
        ;; Update project stats
        (let (
            (new-volume (+ (get volume-traded stats) total-price))
            (new-trades (+ (get total-trades stats) u1))
            (new-avg (/ new-volume new-trades))
        )
            (map-set project-stats project-id
                (merge stats {
                    total-trades: new-trades,
                    volume-traded: new-volume,
                    average-price: new-avg,
                    last-sale-price: (get price-per-credit listing)
                })
            )
        )
        
        ;; Update global stats
        (var-set total-volume (+ (var-get total-volume) total-price))
        
        (ok true)
    )
)

;; Cancel listing
(define-public (cancel-listing (listing-id uint))
    (let (
        (listing (unwrap! (map-get? listings listing-id) err-not-found))
        (project-id (get project-id listing))
        (seller (get seller listing))
        (amount (get amount listing))
        (current-balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: seller })))
    )
        (asserts! (is-eq tx-sender seller) err-unauthorized)
        (asserts! (get is-active listing) err-marketplace-closed)
        
        ;; Return credits to seller
        (map-set credit-balances
            { project-id: project-id, holder: seller }
            (+ current-balance amount)
        )
        
        ;; Deactivate listing
        (map-set listings listing-id
            (merge listing { is-active: false })
        )
        
        (ok true)
    )
)

;; Retire credits (permanently offset carbon)
(define-public (retire-credits
    (project-id uint)
    (amount uint)
    (reason (string-utf8 200)))
    (let (
        (retirement-id (+ (var-get retirement-nonce) u1))
        (project (unwrap! (map-get? projects project-id) err-not-found))
        (balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: tx-sender })))
    )
        (asserts! (get is-verified project) err-not-verified)
        (asserts! (>= balance amount) err-insufficient-credits)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (> (len reason) u0) err-invalid-amount)
        
        ;; Remove credits from circulation
        (map-set credit-balances
            { project-id: project-id, holder: tx-sender }
            (- balance amount)
        )
        
        ;; Record retirement
        (map-set retirements retirement-id {
            project-id: project-id,
            amount: amount,
            retired-by: tx-sender,
            retired-at: stacks-block-height,
            reason: reason
        })
        
        ;; Update project
        (map-set projects project-id
            (merge project {
                credits-retired: (+ (get credits-retired project) amount)
            })
        )
        
        ;; Update global stats
        (var-set retirement-nonce retirement-id)
        (var-set total-credits-retired (+ (var-get total-credits-retired) amount))
        
        (ok retirement-id)
    )
)

;; Transfer credits between holders
(define-public (transfer-credits
    (project-id uint)
    (amount uint)
    (recipient principal))
    (let (
        (project (unwrap! (map-get? projects project-id) err-not-found))
        (sender-balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: tx-sender })))
        (recipient-balance (default-to u0 (map-get? credit-balances { project-id: project-id, holder: recipient })))
    )
        (asserts! (get is-verified project) err-not-verified)
        (asserts! (>= sender-balance amount) err-insufficient-credits)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (not (is-eq tx-sender recipient)) err-unauthorized)
        
        ;; Update balances
        (map-set credit-balances
            { project-id: project-id, holder: tx-sender }
            (- sender-balance amount)
        )
        
        (map-set credit-balances
            { project-id: project-id, holder: recipient }
            (+ recipient-balance amount)
        )
        
        ;; Update holder status for recipient
        (update-holder-status project-id recipient (+ recipient-balance amount))
        
        (ok true)
    )
)

;; Update project description
(define-public (update-project-description
    (project-id uint)
    (new-description (string-utf8 500)))
    (let (
        (project (unwrap! (map-get? projects project-id) err-not-found))
    )
        (asserts! (is-eq tx-sender (get developer project)) err-unauthorized)
        (asserts! (> (len new-description) u0) err-invalid-amount)
        
        (map-set projects project-id
            (merge project { description: new-description })
        )
        
        (ok true)
    )
)

;; Deactivate verifier (admin only)
(define-public (deactivate-verifier (verifier principal))
    (let (
        (verifier-info (unwrap! (map-get? verifiers verifier) err-not-found))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set verifiers verifier
            (merge verifier-info { is-active: false })
        )
        
        (ok true)
    )
)