(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_INCIDENT (err u101))
(define-constant ERR_INCIDENT_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_VERIFIED (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant ERR_ANIMAL_NOT_FOUND (err u105))
(define-constant ERR_ALREADY_CLAIMED (err u106))
(define-constant ERR_INVALID_LOCATION (err u107))
(define-constant ERR_ALERT_NOT_FOUND (err u108))
(define-constant ERR_ALERT_EXPIRED (err u109))
(define-constant ERR_ALREADY_ACKNOWLEDGED (err u110))
(define-constant ERR_ALREADY_VOTED (err u111))
(define-constant ERR_INSUFFICIENT_STAKE (err u112))
(define-constant ERR_STAKE_NOT_FOUND (err u113))

(define-data-var incident-counter uint u0)
(define-data-var animal-counter uint u0)
(define-data-var bounty-pool uint u0)
(define-data-var alert-counter uint u0)
(define-data-var vote-threshold uint u3)
(define-data-var stake-counter uint u0)
(define-data-var grant-counter uint u0)

(define-map incidents 
    uint 
    {
        reporter: principal,
        latitude: int,
        longitude: int,
        incident-type: (string-ascii 50),
        description: (string-ascii 500),
        timestamp: uint,
        verified: bool,
        reward-amount: uint,
        claimed: bool
    }
)

(define-map animals 
    uint 
    {
        species: (string-ascii 50),
        tag-id: (string-ascii 20),
        location-lat: int,
        location-lon: int,
        health-status: (string-ascii 20),
        last-updated: uint,
        ranger-id: principal
    }
)

(define-map rangers 
    principal 
    {
        name: (string-ascii 100),
        verified: bool,
        total-verifications: uint,
        reputation-score: uint
    }
)

(define-map bounties 
    uint 
    {
        incident-id: uint,
        amount: uint,
        funder: principal,
        active: bool
    }
)

(define-map donations 
    principal 
    {
        total-donated: uint,
        incident-count: uint
    }
)

(define-map emergency-alerts 
    uint 
    {
        ranger: principal,
        latitude: int,
        longitude: int,
        severity: uint,
        alert-type: (string-ascii 50),
        description: (string-ascii 500),
        timestamp: uint,
        expiry-block: uint,
        active: bool
    }
)

(define-map alert-acknowledgments
    {alert-id: uint, ranger: principal}
    {
        acknowledged: bool,
        response-time: uint
    }
)

(define-map incident-votes
    {incident-id: uint, ranger: principal}
    {
        vote: bool,
        timestamp: uint
    }
)

(define-map incident-vote-counts
    uint
    {
        positive-votes: uint,
        total-votes: uint
    }
)

(define-map ranger-stakes
    principal
    {
        amount: uint,
        stake-id: uint,
        timestamp: uint,
        active: bool
    }
)

(define-map stake-rewards
    uint
    {
        ranger: principal,
        reward-amount: uint,
        claimed: bool
    }
)

(define-map animal-sponsorships
    {animal-id: uint, sponsor: principal}
    {
        amount: uint,
        timestamp: uint
    }
)

(define-map conservation-grants
    uint
    {
        ranger: principal,
        project-title: (string-ascii 100),
        description: (string-ascii 500),
        requested-amount: uint,
        approved: bool,
        funded: bool,
        timestamp: uint
    }
)

(define-constant ERR_GRANT_NOT_FOUND (err u114))
(define-constant ERR_CERTIFICATION_NOT_FOUND (err u115))

(define-map ranger-certifications
    uint
    {
        ranger: principal,
        certification-type: (string-ascii 50),
        approved: bool,
        timestamp: uint
    }
)

(define-data-var certification-counter uint u0)

(define-public (register-ranger (name (string-ascii 100)))
    (begin
        (map-set rangers tx-sender {
            name: name,
            verified: false,
            total-verifications: u0,
            reputation-score: u0
        })
        (ok true)
    )
)

(define-public (verify-ranger (ranger principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (match (map-get? rangers ranger)
            ranger-data (begin
                (map-set rangers ranger (merge ranger-data { verified: true }))
                (ok true)
            )
            ERR_UNAUTHORIZED
        )
    )
)

(define-public (register-animal (species (string-ascii 50)) (tag-id (string-ascii 20)) (lat int) (lon int))
    (let ((animal-id (+ (var-get animal-counter) u1)))
        (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (and (>= lat -90000000) (<= lat 90000000)) ERR_INVALID_LOCATION)
            (asserts! (and (>= lon -180000000) (<= lon 180000000)) ERR_INVALID_LOCATION)
            (map-set animals animal-id {
                species: species,
                tag-id: tag-id,
                location-lat: lat,
                location-lon: lon,
                health-status: "healthy",
                last-updated: stacks-block-height,
                ranger-id: tx-sender
            })
            (var-set animal-counter animal-id)
            (ok animal-id)
        )
    )
)

(define-public (update-animal-location (animal-id uint) (lat int) (lon int))
    (match (map-get? animals animal-id)
        animal-data (begin
            (asserts! (is-eq tx-sender (get ranger-id animal-data)) ERR_UNAUTHORIZED)
            (asserts! (and (>= lat -90000000) (<= lat 90000000)) ERR_INVALID_LOCATION)
            (asserts! (and (>= lon -180000000) (<= lon 180000000)) ERR_INVALID_LOCATION)
            (map-set animals animal-id (merge animal-data {
                location-lat: lat,
                location-lon: lon,
                last-updated: stacks-block-height
            }))
            (ok true)
        )
        ERR_ANIMAL_NOT_FOUND
    )
)

(define-public (update-animal-health (animal-id uint) (health-status (string-ascii 20)))
    (match (map-get? animals animal-id)
        animal-data (begin
            (asserts! (is-eq tx-sender (get ranger-id animal-data)) ERR_UNAUTHORIZED)
            (map-set animals animal-id (merge animal-data {
                health-status: health-status,
                last-updated: stacks-block-height
            }))
            (ok true)
        )
        ERR_ANIMAL_NOT_FOUND
    )
)

(define-public (report-incident (lat int) (lon int) (incident-type (string-ascii 50)) (description (string-ascii 500)))
    (let ((incident-id (+ (var-get incident-counter) u1)))
        (begin
            (asserts! (and (>= lat -90000000) (<= lat 90000000)) ERR_INVALID_LOCATION)
            (asserts! (and (>= lon -180000000) (<= lon 180000000)) ERR_INVALID_LOCATION)
            (asserts! (> (len incident-type) u0) ERR_INVALID_INCIDENT)
            (asserts! (> (len description) u0) ERR_INVALID_INCIDENT)
            (map-set incidents incident-id {
                reporter: tx-sender,
                latitude: lat,
                longitude: lon,
                incident-type: incident-type,
                description: description,
                timestamp: stacks-block-height,
                verified: false,
                reward-amount: u0,
                claimed: false
            })
            (var-set incident-counter incident-id)
            (ok incident-id)
        )
    )
)

(define-public (verify-incident (incident-id uint) (reward-amount uint))
    (match (map-get? incidents incident-id)
        incident-data (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (not (get verified incident-data)) ERR_ALREADY_VERIFIED)
            (map-set incidents incident-id (merge incident-data {
                verified: true,
                reward-amount: reward-amount
            }))
            (ok (update-ranger-stats tx-sender))
        )
        ERR_INCIDENT_NOT_FOUND
    )
)

(define-public (claim-reward (incident-id uint))
    (match (map-get? incidents incident-id)
        incident-data (begin
            (asserts! (is-eq tx-sender (get reporter incident-data)) ERR_UNAUTHORIZED)
            (asserts! (get verified incident-data) ERR_INVALID_INCIDENT)
            (asserts! (not (get claimed incident-data)) ERR_ALREADY_CLAIMED)
            (asserts! (>= (var-get bounty-pool) (get reward-amount incident-data)) ERR_INSUFFICIENT_FUNDS)
            (try! (as-contract (stx-transfer? (get reward-amount incident-data) tx-sender (get reporter incident-data))))
            (var-set bounty-pool (- (var-get bounty-pool) (get reward-amount incident-data)))
            (map-set incidents incident-id (merge incident-data { claimed: true }))
            (ok true)
        )
        ERR_INCIDENT_NOT_FOUND
    )
)

(define-public (donate-to-bounty-pool (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INSUFFICIENT_FUNDS)
        (asserts! (>= (stx-get-balance tx-sender) amount) ERR_INSUFFICIENT_FUNDS)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set bounty-pool (+ (var-get bounty-pool) amount))
        (match (map-get? donations tx-sender)
            donor-data (map-set donations tx-sender (merge donor-data {
                total-donated: (+ (get total-donated donor-data) amount)
            }))
            (map-set donations tx-sender {
                total-donated: amount,
                incident-count: u0
            })
        )
        (ok amount)
    )
)

(define-public (create-bounty (incident-id uint) (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INSUFFICIENT_FUNDS)
        (asserts! (>= (stx-get-balance tx-sender) amount) ERR_INSUFFICIENT_FUNDS)
        (match (map-get? incidents incident-id)
            incident-data (begin
                (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
                (var-set bounty-pool (+ (var-get bounty-pool) amount))
                (map-set bounties incident-id {
                    incident-id: incident-id,
                    amount: amount,
                    funder: tx-sender,
                    active: true
                })
                (ok true)
            )
            ERR_INCIDENT_NOT_FOUND
        )
    )
)

(define-public (create-emergency-alert (lat int) (lon int) (severity uint) (alert-type (string-ascii 50)) (description (string-ascii 500)) (expiry-hours uint))
    (let ((alert-id (+ (var-get alert-counter) u1))
          (expiry-block (+ stacks-block-height (* expiry-hours u144))))
        (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (and (>= lat -90000000) (<= lat 90000000)) ERR_INVALID_LOCATION)
            (asserts! (and (>= lon -180000000) (<= lon 180000000)) ERR_INVALID_LOCATION)
            (asserts! (and (>= severity u1) (<= severity u4)) ERR_INVALID_INCIDENT)
            (asserts! (> (len alert-type) u0) ERR_INVALID_INCIDENT)
            (asserts! (> (len description) u0) ERR_INVALID_INCIDENT)
            (asserts! (and (>= expiry-hours u1) (<= expiry-hours u72)) ERR_INVALID_INCIDENT)
            (map-set emergency-alerts alert-id {
                ranger: tx-sender,
                latitude: lat,
                longitude: lon,
                severity: severity,
                alert-type: alert-type,
                description: description,
                timestamp: stacks-block-height,
                expiry-block: expiry-block,
                active: true
            })
            (var-set alert-counter alert-id)
            (ok alert-id)
        )
    )
)

(define-public (acknowledge-alert (alert-id uint))
    (match (map-get? emergency-alerts alert-id)
        alert-data (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (get active alert-data) ERR_ALERT_EXPIRED)
            (asserts! (<= stacks-block-height (get expiry-block alert-data)) ERR_ALERT_EXPIRED)
            (match (map-get? alert-acknowledgments {alert-id: alert-id, ranger: tx-sender})
                existing-ack ERR_ALREADY_ACKNOWLEDGED
                (begin
                    (map-set alert-acknowledgments {alert-id: alert-id, ranger: tx-sender} {
                        acknowledged: true,
                        response-time: (- stacks-block-height (get timestamp alert-data))
                    })
                    (ok true)
                )
            )
        )
        ERR_ALERT_NOT_FOUND
    )
)

(define-public (deactivate-alert (alert-id uint))
    (match (map-get? emergency-alerts alert-id)
        alert-data (begin
            (asserts! (or (is-eq tx-sender (get ranger alert-data)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
            (map-set emergency-alerts alert-id (merge alert-data { active: false }))
            (ok true)
        )
        ERR_ALERT_NOT_FOUND
    )
)

(define-private (update-ranger-stats (ranger principal))
    (match (map-get? rangers ranger)
        ranger-data (begin
            (map-set rangers ranger (merge ranger-data {
                total-verifications: (+ (get total-verifications ranger-data) u1),
                reputation-score: (+ (get reputation-score ranger-data) u10)
            }))
            (ok true)
        )
        (ok false)
    )
)

(define-private (is-ranger-verified (ranger principal))
    (match (map-get? rangers ranger)
        ranger-data (get verified ranger-data)
        false
    )
)

(define-read-only (get-incident (incident-id uint))
    (map-get? incidents incident-id)
)

(define-read-only (get-animal (animal-id uint))
    (map-get? animals animal-id)
)

(define-read-only (get-ranger (ranger principal))
    (map-get? rangers ranger)
)

(define-read-only (get-bounty-pool)
    (var-get bounty-pool)
)

(define-read-only (get-total-incidents)
    (var-get incident-counter)
)

(define-read-only (get-total-animals)
    (var-get animal-counter)
)

(define-read-only (get-donation-stats (donor principal))
    (map-get? donations donor)
)

(define-read-only (get-emergency-alert (alert-id uint))
    (map-get? emergency-alerts alert-id)
)

(define-read-only (get-alert-acknowledgment (alert-id uint) (ranger principal))
    (map-get? alert-acknowledgments {alert-id: alert-id, ranger: ranger})
)

(define-read-only (get-total-alerts)
    (var-get alert-counter)
)

(define-read-only (is-alert-active (alert-id uint))
    (match (map-get? emergency-alerts alert-id)
        alert-data (and
            (get active alert-data)
            (<= stacks-block-height (get expiry-block alert-data))
        )
        false
    )
)

(define-read-only (get-ranger-stake (ranger principal))
    (map-get? ranger-stakes ranger)
)

(define-read-only (get-stake-reward (stake-id uint))
    (map-get? stake-rewards stake-id)
)

(define-read-only (get-animal-sponsorship (animal-id uint) (sponsor principal))
    (map-get? animal-sponsorships {animal-id: animal-id, sponsor: sponsor})
)

(define-read-only (get-total-stakes)
    (var-get stake-counter)
)

(define-public (vote-on-incident (incident-id uint) (vote bool))
    (match (map-get? incidents incident-id)
        incident-data (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (not (get verified incident-data)) ERR_ALREADY_VERIFIED)
            (match (map-get? incident-votes {incident-id: incident-id, ranger: tx-sender})
                existing-vote ERR_ALREADY_VOTED
                (let ((current-count (default-to {positive-votes: u0, total-votes: u0} (map-get? incident-vote-counts incident-id)))
                      (new-positive (if vote (+ (get positive-votes current-count) u1) (get positive-votes current-count)))
                      (new-total (+ (get total-votes current-count) u1)))
                    (map-set incident-votes {incident-id: incident-id, ranger: tx-sender} {
                        vote: vote,
                        timestamp: stacks-block-height
                    })
                    (map-set incident-vote-counts incident-id {
                        positive-votes: new-positive,
                        total-votes: new-total
                    })
                    (ok true)
                )
            )
        )
        ERR_INCIDENT_NOT_FOUND
    )
)

(define-read-only (get-positive-vote-count (incident-id uint))
    (get positive-votes (default-to {positive-votes: u0, total-votes: u0} (map-get? incident-vote-counts incident-id)))
)

(define-public (finalize-incident-votes (incident-id uint) (reward-amount uint))
    (match (map-get? incidents incident-id)
        incident-data (begin
            (asserts! (not (get verified incident-data)) ERR_ALREADY_VERIFIED)
            (asserts! (>= (get-positive-vote-count incident-id) (var-get vote-threshold)) ERR_UNAUTHORIZED)
            (asserts! (>= (var-get bounty-pool) reward-amount) ERR_INSUFFICIENT_FUNDS)
            (map-set incidents incident-id (merge incident-data {
                verified: true,
                reward-amount: reward-amount
            }))
            (ok true)
        )
        ERR_INCIDENT_NOT_FOUND
    )
)

(define-public (stake-for-rewards (amount uint))
    (let ((stake-id (+ (var-get stake-counter) u1)))
        (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (> amount u0) ERR_INSUFFICIENT_STAKE)
            (asserts! (>= (stx-get-balance tx-sender) amount) ERR_INSUFFICIENT_FUNDS)
            (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
            (map-set ranger-stakes tx-sender {
                amount: amount,
                stake-id: stake-id,
                timestamp: stacks-block-height,
                active: true
            })
            (var-set stake-counter stake-id)
            (ok stake-id)
        )
    )
)

(define-public (unstake-rewards (stake-id uint))
    (match (map-get? ranger-stakes tx-sender)
        stake-data (begin
            (asserts! (get active stake-data) ERR_STAKE_NOT_FOUND)
            (asserts! (is-eq stake-id (get stake-id stake-data)) ERR_STAKE_NOT_FOUND)
            (try! (as-contract (stx-transfer? (get amount stake-data) tx-sender tx-sender)))
            (map-set ranger-stakes tx-sender (merge stake-data { active: false }))
            (ok true)
        )
        ERR_STAKE_NOT_FOUND
    )
)

(define-public (claim-stake-rewards (stake-id uint))
    (match (map-get? ranger-stakes tx-sender)
        stake-data (begin
            (asserts! (get active stake-data) ERR_STAKE_NOT_FOUND)
            (asserts! (is-eq stake-id (get stake-id stake-data)) ERR_STAKE_NOT_FOUND)
            (let ((reward-amount (* (get amount stake-data) u1)))
                (asserts! (>= (var-get bounty-pool) reward-amount) ERR_INSUFFICIENT_FUNDS)
                (try! (as-contract (stx-transfer? reward-amount tx-sender tx-sender)))
                (var-set bounty-pool (- (var-get bounty-pool) reward-amount))
                (map-set stake-rewards stake-id {
                    ranger: tx-sender,
                    reward-amount: reward-amount,
                    claimed: true
                })
                (ok reward-amount)
            )
        )
        ERR_STAKE_NOT_FOUND
    )
)

(define-public (sponsor-animal (animal-id uint) (amount uint))
    (begin
        (asserts! (> amount u0) ERR_INSUFFICIENT_FUNDS)
        (asserts! (>= (stx-get-balance tx-sender) amount) ERR_INSUFFICIENT_FUNDS)
        (match (map-get? animals animal-id)
            animal-data (begin
                (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
                (var-set bounty-pool (+ (var-get bounty-pool) amount))
                (map-set animal-sponsorships {animal-id: animal-id, sponsor: tx-sender} {
                    amount: amount,
                    timestamp: stacks-block-height
                })
                (ok amount)
            )
            ERR_ANIMAL_NOT_FOUND
        )
    )
)
(define-public (apply-for-certification (certification-type (string-ascii 50)))
    (let ((cert-id (+ (var-get certification-counter) u1)))
        (begin
            (asserts! (is-ranger-verified tx-sender) ERR_UNAUTHORIZED)
            (asserts! (> (len certification-type) u0) ERR_INVALID_INCIDENT)
            (map-set ranger-certifications cert-id {
                ranger: tx-sender,
                certification-type: certification-type,
                approved: false,
                timestamp: stacks-block-height
            })
            (var-set certification-counter cert-id)
            (ok cert-id)
        )
    )
)

(define-public (approve-certification (cert-id uint))
    (match (map-get? ranger-certifications cert-id)
        cert-data (begin
            (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
            (asserts! (not (get approved cert-data)) ERR_ALREADY_VERIFIED)
            (map-set ranger-certifications cert-id (merge cert-data { approved: true }))
            (unwrap-panic (update-ranger-stats (get ranger cert-data)))
            (ok true)
        )
        ERR_CERTIFICATION_NOT_FOUND
    )
)

(define-read-only (get-conservation-grant (grant-id uint))
    (map-get? conservation-grants grant-id)
)

(define-read-only (get-total-grants)
    (var-get grant-counter)
)

(define-read-only (get-certification (cert-id uint))
    (map-get? ranger-certifications cert-id)
)

(define-read-only (get-total-certifications)
    (var-get certification-counter)
)
