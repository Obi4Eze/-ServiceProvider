;; Service Provider Network - Production Ready
;; Decentralized marketplace for service providers

(define-constant ERR-UNAUTHORIZED u1)
(define-constant ERR-INVALID-SERVICE u2)
(define-constant ERR-INSUFFICIENT-FUNDS u3)
(define-constant ERR-NOT-PROVIDER u4)
(define-constant ERR-TRANSFER-FAILED u5)

(define-data-var contract-owner principal tx-sender)
(define-data-var provider-counter uint u0)
(define-data-var service-counter uint u0)

(define-map providers uint {
  owner: principal,
  name: (string-ascii 64),
  rating: uint,
  registered-at: uint
})

(define-map services uint {
  provider-id: uint,
  name: (string-ascii 64),
  price: uint,
  active: bool
})

(define-map ratings principal uint)

;; Register provider
(define-public (register-provider (name (string-ascii 64)))
  (let ((provider-id (var-get provider-counter)))
    (begin
      (map-set providers provider-id {
        owner: tx-sender,
        name: name,
        rating: u0,
        registered-at: stacks-block-height
      })
      (var-set provider-counter (+ provider-id u1))
      (ok provider-id))))

;; Add service
(define-public (add-service (provider-id uint) (name (string-ascii 64)) (price uint))
  (let ((provider (map-get? providers provider-id))
        (service-id (var-get service-counter)))
    (begin
      (asserts! (is-some provider) (err ERR-NOT-PROVIDER))
      (asserts! (is-eq tx-sender (get owner (unwrap-panic provider))) (err ERR-UNAUTHORIZED))
      (asserts! (> price u0) (err ERR-INVALID-SERVICE))
      (map-set services service-id {
        provider-id: provider-id,
        name: name,
        price: price,
        active: true
      })
      (var-set service-counter (+ service-id u1))
      (ok service-id))))

;; Purchase service
(define-public (purchase-service (service-id uint))
  (let ((service (map-get? services service-id))
        (price (get price (unwrap-panic service))))
    (begin
      (asserts! (is-some service) (err ERR-INVALID-SERVICE))
      (asserts! (get active (unwrap-panic service)) (err ERR-INVALID-SERVICE))
      (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
      (ok true))))

;; Rate provider
(define-public (rate-provider (provider-id uint) (rating uint))
  (begin
    (asserts! (is-some (map-get? providers provider-id)) (err ERR-NOT-PROVIDER))
    (asserts! (<= rating u5) (err ERR-INVALID-SERVICE))
    (map-set ratings tx-sender rating)
    (ok true)))

;; Get provider
(define-read-only (get-provider (provider-id uint))
  (map-get? providers provider-id))

;; Get service
(define-read-only (get-service (service-id uint))
  (map-get? services service-id))

;; Transfer ownership
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err ERR-UNAUTHORIZED))
    (var-set contract-owner new-owner)
    (ok true)))

;; Get owner
(define-read-only (get-owner)
  (var-get contract-owner))
