;; Card Trading Game Contract

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-invalid-token (err u102))
(define-constant err-token-exists (err u103))
(define-constant err-low-balance (err u104))

;; Define the NFT for cards
(define-non-fungible-token trading-card uint)

;; Data Maps
(define-map token-metadata
   uint    ;; token-id
   {
       title: (string-utf8 50),
       attack: uint,
       defense: uint,
       tier: uint,
       category: (string-utf8 20)
   })

(define-map token-listings
   uint    ;; token-id
   {
       sale-price: uint,
       vendor: principal
   })

;; Variables
(define-data-var token-counter uint u1)

;; Admin Functions
(define-public (mint-token (title (string-utf8 50)) 
                         (attack uint) 
                         (defense uint) 
                         (tier uint)
                         (category (string-utf8 20)))
   (let ((token-id (var-get token-counter)))
       (begin
           (asserts! (is-eq tx-sender contract-owner) err-owner-only)
           (try! (nft-mint? trading-card token-id contract-owner))
           (map-set token-metadata token-id
               {
                   title: title,
                   attack: attack,
                   defense: defense,
                   tier: tier,
                   category: category
               })
           (var-set token-counter (+ token-id u1))
           (ok token-id))))

;; Trading Functions
(define-public (list-token (token-id uint) (sale-price uint))
   (begin
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card token-id) err-invalid-token) tx-sender) 
                err-not-token-owner)
       (try! (nft-transfer? trading-card token-id tx-sender (as-contract tx-sender)))
       (map-set token-listings token-id {sale-price: sale-price, vendor: tx-sender})
       (ok true)))

(define-public (cancel-listing (token-id uint))
   (let ((token-listing (unwrap! (map-get? token-listings token-id) err-invalid-token)))
       (begin
           (asserts! (is-eq (get vendor token-listing) tx-sender) err-not-token-owner)
           (try! (as-contract (nft-transfer? trading-card token-id (as-contract tx-sender) tx-sender)))
           (map-delete token-listings token-id)
           (ok true))))

(define-public (buy-token (token-id uint))
   (let ((market-listing (unwrap! (map-get? token-listings token-id) err-invalid-token))
         (sale-price (get sale-price market-listing))
         (vendor (get vendor market-listing)))
       (begin
           (try! (stx-transfer? sale-price tx-sender vendor))
           (try! (as-contract (nft-transfer? trading-card token-id (as-contract tx-sender) tx-sender)))
           (map-delete token-listings token-id)
           (ok true))))

;; Direct Trading Between Players
(define-public (exchange-tokens (send-token-id uint) (receive-token-id uint) (trading-partner principal))
   (begin
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card send-token-id) err-invalid-token) tx-sender)
                err-not-token-owner)
       (asserts! (is-eq (unwrap! (nft-get-owner? trading-card receive-token-id) err-invalid-token) trading-partner)
                err-not-token-owner)
       (try! (nft-transfer? trading-card send-token-id tx-sender trading-partner))
       (try! (nft-transfer? trading-card receive-token-id trading-partner tx-sender))
       (ok true)))

;; Read-Only Functions
(define-read-only (get-token-metadata (token-id uint))
   (map-get? token-metadata token-id))

(define-read-only (get-token-listing (token-id uint))
   (map-get? token-listings token-id))

(define-read-only (get-token-owner (token-id uint))
   (nft-get-owner? trading-card token-id))