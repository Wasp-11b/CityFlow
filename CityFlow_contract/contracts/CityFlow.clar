;; title: CityFlow
;; version: 1.0.0
;; summary: Urbanization tracking protocol minting synthetic tokens tied to global megacity expansion
;; description: A smart contract system for tracking metropolitan development indices and minting
;;              synthetic tokens representing urbanization growth across global megacities

;; traits
;;

;; token definitions
;; CITY token - synthetic token representing urbanization value
(define-fungible-token city-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-city-not-found (err u102))
(define-constant err-city-already-exists (err u103))
(define-constant err-invalid-value (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-index-too-low (err u106))
(define-constant err-paused (err u107))

;; Minimum development index required for token minting
(define-constant min-development-index u50)

;; Maximum supply cap (100 million tokens with 6 decimals)
(define-constant max-supply u100000000000000)

;; data vars
;;
(define-data-var contract-paused bool false)
(define-data-var total-cities-tracked uint u0)
(define-data-var base-mint-rate uint u1000) ;; Base tokens per index point

;; data maps
;;
;; Megacity registry with development metrics
(define-map cities
    { city-id: uint }
    {
        name: (string-ascii 50),
        population: uint,
        infrastructure-index: uint,  ;; 0-100 scale
        smart-city-index: uint,      ;; 0-100 scale
        expansion-rate: uint,        ;; Percentage growth rate
        registered-block: uint,
        last-updated: uint,
        active: bool
    }
)

;; Track total minted tokens per city
(define-map city-token-supply
    { city-id: uint }
    { minted-amount: uint }
)

;; Authorized data providers who can update city metrics
(define-map authorized-providers
    { provider: principal }
    { authorized: bool }
)

;; User stakes in specific cities
(define-map user-city-stakes
    { user: principal, city-id: uint }
    { staked-amount: uint, stake-block: uint }
)

;; public functions
;;

;; Initialize contract - can only be called once by owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok true)
    )
)

;; Register a new megacity
(define-public (register-city
    (city-id uint)
    (name (string-ascii 50))
    (population uint)
    (infrastructure-index uint)
    (smart-city-index uint)
    (expansion-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? cities { city-id: city-id })) err-city-already-exists)
        (asserts! (<= infrastructure-index u100) err-invalid-value)
        (asserts! (<= smart-city-index u100) err-invalid-value)

        (map-set cities
            { city-id: city-id }
            {
                name: name,
                population: population,
                infrastructure-index: infrastructure-index,
                smart-city-index: smart-city-index,
                expansion-rate: expansion-rate,
                registered-block: stacks-block-height,
                last-updated: stacks-block-height,
                active: true
            }
        )

        (map-set city-token-supply
            { city-id: city-id }
            { minted-amount: u0 }
        )

        (var-set total-cities-tracked (+ (var-get total-cities-tracked) u1))
        (ok true)
    )
)

;; Update city development indices (only authorized providers)
(define-public (update-city-metrics
    (city-id uint)
    (infrastructure-index uint)
    (smart-city-index uint)
    (expansion-rate uint)
    (population uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
            (is-authorized (default-to false (get authorized (map-get? authorized-providers { provider: tx-sender }))))
        )
        (asserts! (or (is-eq tx-sender contract-owner) is-authorized) err-not-authorized)
        (asserts! (<= infrastructure-index u100) err-invalid-value)
        (asserts! (<= smart-city-index u100) err-invalid-value)

        (map-set cities
            { city-id: city-id }
            (merge city {
                infrastructure-index: infrastructure-index,
                smart-city-index: smart-city-index,
                expansion-rate: expansion-rate,
                population: population,
                last-updated: stacks-block-height
            })
        )
        (ok true)
    )
)

;; Mint synthetic tokens based on city development index
(define-public (mint-city-tokens (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
            (development-index (calculate-development-index city-id))
            (mint-amount (calculate-mint-amount development-index))
            (current-supply (unwrap! (get minted-amount (map-get? city-token-supply { city-id: city-id })) err-city-not-found))
        )
        (asserts! (not (var-get contract-paused)) err-paused)
        (asserts! (get active city) err-city-not-found)
        (asserts! (>= development-index min-development-index) err-index-too-low)
        (asserts! (<= (+ (ft-get-supply city-token) mint-amount) max-supply) err-invalid-value)

        (try! (ft-mint? city-token mint-amount tx-sender))

        (map-set city-token-supply
            { city-id: city-id }
            { minted-amount: (+ current-supply mint-amount) }
        )

        (ok mint-amount)
    )
)

;; Stake tokens on a specific city
(define-public (stake-on-city (city-id uint) (amount uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
            (current-stake (default-to { staked-amount: u0, stake-block: u0 }
                (map-get? user-city-stakes { user: tx-sender, city-id: city-id })))
        )
        (asserts! (get active city) err-city-not-found)
        (asserts! (>= (ft-get-balance city-token tx-sender) amount) err-insufficient-balance)

        (try! (ft-transfer? city-token amount tx-sender (as-contract tx-sender)))

        (map-set user-city-stakes
            { user: tx-sender, city-id: city-id }
            {
                staked-amount: (+ (get staked-amount current-stake) amount),
                stake-block: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Unstake tokens from a city
(define-public (unstake-from-city (city-id uint) (amount uint))
    (let
        (
            (stake-info (unwrap! (map-get? user-city-stakes { user: tx-sender, city-id: city-id }) err-insufficient-balance))
        )
        (asserts! (>= (get staked-amount stake-info) amount) err-insufficient-balance)

        (try! (as-contract (ft-transfer? city-token amount tx-sender tx-sender)))

        (map-set user-city-stakes
            { user: tx-sender, city-id: city-id }
            {
                staked-amount: (- (get staked-amount stake-info) amount),
                stake-block: (get stake-block stake-info)
            }
        )
        (ok true)
    )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (ft-transfer? city-token amount sender recipient)
    )
)

;; Add authorized data provider
(define-public (add-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-providers
            { provider: provider }
            { authorized: true }
        )
        (ok true)
    )
)

;; Remove authorized data provider
(define-public (remove-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-providers
            { provider: provider }
            { authorized: false }
        )
        (ok true)
    )
)

;; Pause/unpause contract
(define-public (set-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; Deactivate a city
(define-public (deactivate-city (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set cities
            { city-id: city-id }
            (merge city { active: false })
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get city information
(define-read-only (get-city-info (city-id uint))
    (map-get? cities { city-id: city-id })
)

;; Get total minted tokens for a city
(define-read-only (get-city-token-supply (city-id uint))
    (map-get? city-token-supply { city-id: city-id })
)

;; Get user stake in a city
(define-read-only (get-user-stake (user principal) (city-id uint))
    (map-get? user-city-stakes { user: user, city-id: city-id })
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance city-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply city-token))
)

;; Get contract status
(define-read-only (is-paused)
    (ok (var-get contract-paused))
)

;; Get total tracked cities
(define-read-only (get-total-cities)
    (ok (var-get total-cities-tracked))
)

;; Check if provider is authorized
(define-read-only (is-authorized-provider (provider principal))
    (default-to false (get authorized (map-get? authorized-providers { provider: provider })))
)

;; Calculate composite development index (0-100)
(define-read-only (calculate-development-index (city-id uint))
    (match (map-get? cities { city-id: city-id })
        city
        (let
            (
                (infra (get infrastructure-index city))
                (smart (get smart-city-index city))
                (expansion (get expansion-rate city))
            )
            ;; Weighted average: 40% infrastructure, 40% smart-city, 20% expansion
            (/ (+ (+ (* infra u40) (* smart u40)) (* expansion u20)) u100)
        )
        u0
    )
)

;; Calculate token mint amount based on development index
(define-read-only (calculate-mint-amount (development-index uint))
    (* development-index (var-get base-mint-rate))
)

;; Get token name
(define-read-only (get-name)
    (ok "CityFlow Token")
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok "CITY")
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; private functions
;;

;; Get token URI (for metadata)
(define-read-only (get-token-uri)
    (ok (some "https://cityflow.protocol/metadata"))
)
