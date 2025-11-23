;; title: GrapeLock
;; version: 1.0.0
;; summary: NFT contract for fine wine vintage authentication and provenance
;; description: Issues collectible NFTs for fine wine vintages, securing authentication
;; and immutable provenance data on-chain. Each NFT represents a unique wine bottle
;; with complete provenance history.

;; traits
;; Note: For local development, trait implementation is commented out.
;; Uncomment and update the trait reference when deploying to mainnet/testnet.
;; (use-trait nft-trait 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait.nft-trait)
;; (impl-trait 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait.nft-trait)

;; token definitions
(define-non-fungible-token wine-nft uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-data (err u105))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps

;; Wine metadata structure
(define-map wine-metadata
    uint
    {
        vineyard: (string-ascii 100),
        vintage-year: uint,
        varietal: (string-ascii 50),
        region: (string-ascii 100),
        bottle-number: uint,
        total-bottles: uint,
        authentication-date: uint,
        authenticator: principal
    }
)

;; Provenance tracking - each transfer is recorded
(define-map provenance-records
    { token-id: uint, record-id: uint }
    {
        from: principal,
        to: principal,
        timestamp: uint,
        notes: (string-ascii 256)
    }
)

;; Track number of provenance records per token
(define-map provenance-count
    uint
    uint
)

;; Authorized authenticators (wine experts/certification bodies)
(define-map authorized-authenticators
    principal
    bool
)

;; public functions

;; SIP-009 NFT trait functions
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (is-eq (unwrap! (nft-get-owner? wine-nft token-id) err-token-not-found) sender) err-not-token-owner)

        ;; Transfer the NFT
        (try! (nft-transfer? wine-nft token-id sender recipient))

        ;; Record the transfer in provenance
        (add-provenance-record token-id sender recipient "Ownership transfer")

        (ok true)
    )
)

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok none)
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? wine-nft token-id))
)

;; Mint a new wine NFT (only authorized authenticators)
(define-public (mint-wine-nft
    (recipient principal)
    (vineyard (string-ascii 100))
    (vintage-year uint)
    (varietal (string-ascii 50))
    (region (string-ascii 100))
    (bottle-number uint)
    (total-bottles uint))
    (let
        (
            (new-token-id (+ (var-get last-token-id) u1))
        )
        ;; Check if sender is authorized
        (asserts! (or
            (is-eq tx-sender contract-owner)
            (default-to false (map-get? authorized-authenticators tx-sender))
        ) err-unauthorized)

        ;; Validate input data
        (asserts! (> vintage-year u1900) err-invalid-data)
        (asserts! (> total-bottles u0) err-invalid-data)
        (asserts! (<= bottle-number total-bottles) err-invalid-data)

        ;; Mint the NFT
        (try! (nft-mint? wine-nft new-token-id recipient))

        ;; Store wine metadata
        (map-set wine-metadata new-token-id {
            vineyard: vineyard,
            vintage-year: vintage-year,
            varietal: varietal,
            region: region,
            bottle-number: bottle-number,
            total-bottles: total-bottles,
            authentication-date: stacks-block-height,
            authenticator: tx-sender
        })

        ;; Initialize provenance tracking
        (map-set provenance-count new-token-id u1)
        (map-set provenance-records
            { token-id: new-token-id, record-id: u0 }
            {
                from: tx-sender,
                to: recipient,
                timestamp: stacks-block-height,
                notes: "Initial authentication and minting"
            }
        )

        ;; Update last token ID
        (var-set last-token-id new-token-id)

        (ok new-token-id)
    )
)

;; Add authorized authenticator (only contract owner)
(define-public (add-authenticator (authenticator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-authenticators authenticator true))
    )
)

;; Remove authorized authenticator (only contract owner)
(define-public (remove-authenticator (authenticator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-authenticators authenticator false))
    )
)

;; Add a provenance record note (only token owner)
(define-public (add-provenance-note (token-id uint) (notes (string-ascii 256)))
    (let
        (
            (token-owner (unwrap! (nft-get-owner? wine-nft token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
        (ok (add-provenance-record token-id token-owner token-owner notes))
    )
)

;; read only functions

;; Get wine metadata
(define-read-only (get-wine-metadata (token-id uint))
    (ok (map-get? wine-metadata token-id))
)

;; Get provenance record
(define-read-only (get-provenance-record (token-id uint) (record-id uint))
    (ok (map-get? provenance-records { token-id: token-id, record-id: record-id }))
)

;; Get total provenance records for a token
(define-read-only (get-provenance-count (token-id uint))
    (ok (default-to u0 (map-get? provenance-count token-id)))
)

;; Check if address is authorized authenticator
(define-read-only (is-authorized-authenticator (authenticator principal))
    (ok (or
        (is-eq authenticator contract-owner)
        (default-to false (map-get? authorized-authenticators authenticator))
    ))
)

;; Get full wine information (metadata + current owner)
(define-read-only (get-wine-info (token-id uint))
    (ok {
        metadata: (map-get? wine-metadata token-id),
        owner: (nft-get-owner? wine-nft token-id),
        provenance-records: (default-to u0 (map-get? provenance-count token-id))
    })
)

;; private functions

;; Internal function to add provenance record
(define-private (add-provenance-record
    (token-id uint)
    (from principal)
    (to principal)
    (notes (string-ascii 256)))
    (let
        (
            (current-count (default-to u0 (map-get? provenance-count token-id)))
            (new-record-id current-count)
        )
        ;; Add the new provenance record
        (map-set provenance-records
            { token-id: token-id, record-id: new-record-id }
            {
                from: from,
                to: to,
                timestamp: stacks-block-height,
                notes: notes
            }
        )

        ;; Increment the provenance count
        (map-set provenance-count token-id (+ current-count u1))

        true
    )
)
