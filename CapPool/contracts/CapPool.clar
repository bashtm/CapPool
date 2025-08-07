;; CapPool Smart Contract
;; Define error constants
(define-constant ERR-PERMISSION-DENIED (err u400))
(define-constant ERR-DEAL-ALREADY-INVESTED (err u401))
(define-constant ERR-PORTFOLIO-INSUFFICIENT (err u402))
(define-constant ERR-DEAL-UNAVAILABLE (err u403))
(define-constant ERR-MATURITY-PENDING (err u404))

;; Define data maps
(define-map investment-deals
  { deal-id: uint }
  {
    entrepreneur: principal,
    investor: (optional principal),
    capital-required: uint,
    profit-share: uint,
    maturity-period: uint,
    activation-block: (optional uint),
    deal-phase: (string-ascii 20)
  }
)

(define-map investor-portfolios principal uint)

;; Initialize deal counter
(define-data-var deal-counter uint u0)

;; Define functions
(define-public (propose-deal (capital-required uint) (profit-share uint) (maturity-period uint))
  (let ((deal-id (+ (var-get deal-counter) u1)))
    (map-set investment-deals
      { deal-id: deal-id }
      {
        entrepreneur: tx-sender,
        investor: none,
        capital-required: capital-required,
        profit-share: profit-share,
        maturity-period: maturity-period,
        activation-block: none,
        deal-phase: "PROPOSED"
      }
    )
    (var-set deal-counter deal-id)
    (ok deal-id)
  )
)

(define-public (invest-in-deal (deal-id uint))
  (let (
    (deal (unwrap! (map-get? investment-deals { deal-id: deal-id }) ERR-DEAL-UNAVAILABLE))
    (investor-portfolio (default-to u0 (map-get? investor-portfolios tx-sender)))
  )
    (asserts! (is-none (get investor deal)) ERR-DEAL-ALREADY-INVESTED)
    (asserts! (>= investor-portfolio (get capital-required deal)) ERR-PORTFOLIO-INSUFFICIENT)
   
    (map-set investment-deals { deal-id: deal-id }
      (merge deal {
        investor: (some tx-sender),
        activation-block: (some stacks-block-height),
        deal-phase: "ACTIVE"
      })
    )
    (map-set investor-portfolios tx-sender (- investor-portfolio (get capital-required deal)))
    (map-set investor-portfolios (get entrepreneur deal) (+ (default-to u0 (map-get? investor-portfolios (get entrepreneur deal))) (get capital-required deal)))
    (ok true)
  )
)

(define-public (execute-returns (deal-id uint))
  (let (
    (deal (unwrap! (map-get? investment-deals { deal-id: deal-id }) ERR-DEAL-UNAVAILABLE))
    (entrepreneur-portfolio (default-to u0 (map-get? investor-portfolios tx-sender)))
    (total-returns (+ (get capital-required deal) (/ (* (get capital-required deal) (get profit-share deal)) u100)))
  )
    (asserts! (is-eq (get entrepreneur deal) tx-sender) ERR-PERMISSION-DENIED)
    (asserts! (is-eq (get deal-phase deal) "ACTIVE") ERR-DEAL-UNAVAILABLE)
    (asserts! (>= (- stacks-block-height (unwrap! (get activation-block deal) ERR-DEAL-UNAVAILABLE)) (get maturity-period deal)) ERR-MATURITY-PENDING)
    (asserts! (>= entrepreneur-portfolio total-returns) ERR-PORTFOLIO-INSUFFICIENT)
   
    (map-set investor-portfolios tx-sender (- entrepreneur-portfolio total-returns))
    (map-set investor-portfolios (unwrap! (get investor deal) ERR-DEAL-UNAVAILABLE) (+ (default-to u0 (map-get? investor-portfolios (unwrap! (get investor deal) ERR-DEAL-UNAVAILABLE))) total-returns))
    (map-set investment-deals { deal-id: deal-id } (merge deal { deal-phase: "CLOSED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-deal (deal-id uint))
  (map-get? investment-deals { deal-id: deal-id })
)

(define-read-only (get-portfolio-value (user principal))
  (default-to u0 (map-get? investor-portfolios user))
)