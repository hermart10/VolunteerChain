;; VolunteerChain - Community Service Tracking with Rewards
;; Track volunteer hours, organize drives, earn community tokens

(define-constant supervisor tx-sender)
(define-constant err-supervisor-only (err u500))
(define-constant err-not-found (err u501))
(define-constant err-duplicate (err u502))
(define-constant err-invalid (err u503))

(define-constant token-label "Community Token")
(define-constant token-id "CMT")
(define-constant max-circulation u80000000000)

(define-constant education-reward u4500000)
(define-constant healthcare-reward u5500000)
(define-constant environment-reward u6000000)
(define-constant elderly-reward u4000000)

(define-data-var tokens-minted uint u0)
(define-data-var service-counter uint u1)
(define-data-var drive-counter uint u1)

(define-map wallet-balances principal uint)

(define-map volunteers
  principal
  {
    volunteer-name: (string-ascii 26),
    hours-served: uint,
    impact-points: uint,
    volunteer-rank: uint,
    service-streak: uint,
    joined-block: uint
  }
)

(define-map service-records
  uint
  {
    volunteer: principal,
    service-area: (string-ascii 14),
    activity: (string-ascii 90),
    hours-logged: uint,
    beneficiaries: uint,
    recorded-at: uint,
    verified: bool
  }
)

(define-map community-drives
  uint
  {
    organizer: principal,
    drive-title: (string-ascii 56),
    objective: (string-ascii 110),
    hours-needed: uint,
    weeks-active: uint,
    participants: uint,
    incentive-pool: uint,
    active: bool
  }
)

(define-map drive-participants
  { drive-id: uint, volunteer: principal }
  {
    hours-contributed: uint,
    completed: bool
  }
)

(define-read-only (token-name)
  (ok token-label)
)

(define-read-only (token-symbol)
  (ok token-id)
)

(define-read-only (wallet-balance (account principal))
  (ok (default-to u0 (map-get? wallet-balances account)))
)

(define-private (issue-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? wallet-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total (+ (var-get tokens-minted) amount))
  )
    (asserts! (<= new-total max-circulation) err-invalid)
    (map-set wallet-balances recipient new-balance)
    (var-set tokens-minted new-total)
    (ok amount)
  )
)

(define-public (log-service (area (string-ascii 14)) (activity (string-ascii 90)) (hours uint) (people-helped uint))
  (let (
    (record-id (var-get service-counter))
    (volunteer-data (default-to 
      {volunteer-name: "", hours-served: u0, impact-points: u0, volunteer-rank: u1, service-streak: u0, joined-block: block-height}
      (map-get? volunteers tx-sender)))
  )
    (asserts! (> hours u0) err-invalid)
    (asserts! (> (len activity) u0) err-invalid)
    
    (map-set service-records record-id {
      volunteer: tx-sender,
      service-area: area,
      activity: activity,
      hours-logged: hours,
      beneficiaries: people-helped,
      recorded-at: block-height,
      verified: false
    })
    
    (let (
      (impact-calc (+ (* hours u100) (* people-helped u50)))
    )
      (map-set volunteers tx-sender
        (merge volunteer-data {
          hours-served: (+ (get hours-served volunteer-data) hours),
          impact-points: (+ (get impact-points volunteer-data) impact-calc)
        })
      )
    )
    
    (let (
      (reward (if (is-eq area "education") education-reward
              (if (is-eq area "healthcare") healthcare-reward
              (if (is-eq area "environment") environment-reward
              elderly-reward))))
    )
      (try! (issue-tokens tx-sender reward))
    )
    
    (var-set service-counter (+ record-id u1))
    (ok record-id)
  )
)

(define-public (initiate-drive (title (string-ascii 56)) (objective (string-ascii 110)) (hours-target uint) (duration-weeks uint))
  (let (
    (drive-id (var-get drive-counter))
  )
    (asserts! (> hours-target u0) err-invalid)
    (asserts! (and (> duration-weeks u0) (<= duration-weeks u26)) err-invalid)
    
    (map-set community-drives drive-id {
      organizer: tx-sender,
      drive-title: title,
      objective: objective,
      hours-needed: hours-target,
      weeks-active: duration-weeks,
      participants: u0,
      incentive-pool: u0,
      active: true
    })
    
    (var-set drive-counter (+ drive-id u1))
    (ok drive-id)
  )
)

(define-public (join-drive (drive-id uint))
  (let (
    (drive-info (unwrap! (map-get? community-drives drive-id) err-not-found))
  )
    (asserts! (get active drive-info) err-invalid)
    (asserts! (is-none (map-get? drive-participants {drive-id: drive-id, volunteer: tx-sender})) err-duplicate)
    
    (map-set drive-participants {drive-id: drive-id, volunteer: tx-sender} {
      hours-contributed: u0,
      completed: false
    })
    
    (map-set community-drives drive-id
      (merge drive-info {participants: (+ (get participants drive-info) u1)})
    )
    (ok true)
  )
)

(define-public (set-volunteer-name (name (string-ascii 26)))
  (let (
    (data (default-to 
      {volunteer-name: "", hours-served: u0, impact-points: u0, volunteer-rank: u1, service-streak: u0, joined-block: block-height}
      (map-get? volunteers tx-sender)))
  )
    (asserts! (> (len name) u0) err-invalid)
    (map-set volunteers tx-sender (merge data {volunteer-name: name}))
    (ok true)
  )
)

(define-read-only (get-volunteer-profile (volunteer-addr principal))
  (map-get? volunteers volunteer-addr)
)

(define-read-only (get-service-record (record-id uint))
  (map-get? service-records record-id)
)

(define-read-only (get-drive-info (drive-id uint))
  (map-get? community-drives drive-id)
)

(define-read-only (get-participation (drive-id uint) (volunteer-addr principal))
  (map-get? drive-participants {drive-id: drive-id, volunteer: volunteer-addr})
)

(define-public (verify-service (record-id uint))
  (let (
    (record (unwrap! (map-get? service-records record-id) err-not-found))
  )
    (asserts! (is-eq tx-sender supervisor) err-supervisor-only)
    (map-set service-records record-id (merge record {verified: true}))
    (ok true)
  )
)