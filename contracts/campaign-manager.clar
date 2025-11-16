(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_NOT_FOUND (err u2))

(define-map campaigns
  { id: uint }
  { name: (string-ascii 64), manager: principal, status: (string-ascii 16), budget: uint, created-at: uint }
)

(define-map responses
  { campaign-id: uint, response-id: uint }
  { lead-source: (string-ascii 32), conversion: bool, response-date: uint }
)

(define-map media-buys
  { campaign-id: uint, channel: (string-ascii 32) }
  { spend: uint, impressions: uint, clicks: uint }
)

(define-read-only (get-campaign (id uint))
  (map-get? campaigns { id: id })
)

(define-read-only (get-response (campaign-id uint) (response-id uint))
  (map-get? responses { campaign-id: campaign-id, response-id: response-id })
)

(define-read-only (get-media-buy (campaign-id uint) (channel (string-ascii 32)))
  (map-get? media-buys { campaign-id: campaign-id, channel: channel })
)

(define-public (create-campaign (id uint) (name (string-ascii 64)) (budget uint))
  (begin
    (map-insert campaigns
      { id: id }
      { name: name, manager: tx-sender, status: "active", budget: budget, created-at: block-height }
    )
    (ok id)
  )
)

(define-public (track-response (campaign-id uint) (response-id uint) (source (string-ascii 32)) (converted bool))
  (let
    ((campaign (unwrap! (map-get? campaigns { id: campaign-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager campaign)) ERR_UNAUTHORIZED)
    (map-insert responses
      { campaign-id: campaign-id, response-id: response-id }
      { lead-source: source, conversion: converted, response-date: block-height }
    )
    (ok true)
  )
)

(define-public (record-media-buy (campaign-id uint) (channel (string-ascii 32)) (spend uint) (impressions uint) (clicks uint))
  (let
    ((campaign (unwrap! (map-get? campaigns { id: campaign-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager campaign)) ERR_UNAUTHORIZED)
    (map-insert media-buys
      { campaign-id: campaign-id, channel: channel }
      { spend: spend, impressions: impressions, clicks: clicks }
    )
    (ok true)
  )
)

(define-public (update-campaign-status (campaign-id uint) (new-status (string-ascii 16)))
  (let
    ((campaign (unwrap! (map-get? campaigns { id: campaign-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager campaign)) ERR_UNAUTHORIZED)
    (map-set campaigns
      { id: campaign-id }
      { name: (get name campaign), manager: (get manager campaign), status: new-status, budget: (get budget campaign), created-at: (get created-at campaign) }
    )
    (ok true)
  )
)

(define-public (optimize-conversion (campaign-id uint) (new-budget uint))
  (let
    ((campaign (unwrap! (map-get? campaigns { id: campaign-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender (get manager campaign)) ERR_UNAUTHORIZED)
    (map-set campaigns
      { id: campaign-id }
      { name: (get name campaign), manager: (get manager campaign), status: (get status campaign), budget: new-budget, created-at: (get created-at campaign) }
    )
    (ok true)
  )
)


;; title: campaign-manager
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

