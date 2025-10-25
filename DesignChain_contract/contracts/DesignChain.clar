;; title: DesignChain
;; version: 1.0.0
;; summary: Visual arts selection protocol with merit-based voting
;; description: A decentralized protocol for submitting, voting on, and selecting visual artworks
;; using a merit-based voting system where users earn reputation through participation.

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ARTWORK-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-CLOSED (err u103))
(define-constant ERR-INVALID-VOTING-POWER (err u104))
(define-constant ERR-ARTWORK-ALREADY-EXISTS (err u105))
(define-constant ERR-INSUFFICIENT-VOTING-POWER (err u106))

;; Voting periods in blocks (approximately 144 blocks per day on Stacks)
(define-constant VOTING-PERIOD u1008) ;; ~7 days

;; data vars
(define-data-var artwork-id-nonce uint u0)
(define-data-var total-artworks uint u0)

;; data maps

;; Artwork submissions
(define-map artworks
    { artwork-id: uint }
    {
        artist: principal,
        title: (string-ascii 100),
        description: (string-utf8 500),
        ipfs-hash: (string-ascii 64),
        votes-for: uint,
        votes-against: uint,
        submission-block: uint,
        voting-end-block: uint,
        is-active: bool
    }
)

;; User merit/reputation tracking
(define-map user-merit
    { user: principal }
    {
        reputation-score: uint,
        artworks-submitted: uint,
        votes-cast: uint,
        successful-submissions: uint
    }
)

;; Track votes per user per artwork
(define-map votes
    { artwork-id: uint, voter: principal }
    {
        vote-power: uint,
        vote-type: bool ;; true = for, false = against
    }
)

;; Helper function to get next artwork ID
(define-private (get-next-artwork-id)
    (let
        ((current-id (var-get artwork-id-nonce)))
        (var-set artwork-id-nonce (+ current-id u1))
        current-id
    )
)

;; Helper function to calculate voting power based on merit
(define-private (calculate-voting-power (user principal))
    (let
        ((merit-data (default-to
            { reputation-score: u1, artworks-submitted: u0, votes-cast: u0, successful-submissions: u0 }
            (map-get? user-merit { user: user }))))
        ;; Base voting power is 1, can increase with reputation
        (+ u1 (/ (get reputation-score merit-data) u10))
    )
)

;; Initialize user merit if not exists
(define-private (initialize-user-merit (user principal))
    (if (is-none (map-get? user-merit { user: user }))
        (map-set user-merit
            { user: user }
            {
                reputation-score: u1,
                artworks-submitted: u0,
                votes-cast: u0,
                successful-submissions: u0
            }
        )
        true
    )
)

;; Update user merit statistics
(define-private (update-user-merit-vote (user principal))
    (let
        ((current-merit (unwrap! (map-get? user-merit { user: user }) false)))
        (map-set user-merit
            { user: user }
            (merge current-merit {
                votes-cast: (+ (get votes-cast current-merit) u1),
                reputation-score: (+ (get reputation-score current-merit) u1)
            })
        )
    )
)

;; public functions

;; Submit a new artwork for voting
(define-public (submit-artwork (title (string-ascii 100)) (description (string-utf8 500)) (ipfs-hash (string-ascii 64)))
    (let
        ((artwork-id (get-next-artwork-id))
         (current-block stacks-block-height))

        ;; Initialize merit if needed
        (initialize-user-merit tx-sender)

        ;; Create artwork entry
        (map-set artworks
            { artwork-id: artwork-id }
            {
                artist: tx-sender,
                title: title,
                description: description,
                ipfs-hash: ipfs-hash,
                votes-for: u0,
                votes-against: u0,
                submission-block: current-block,
                voting-end-block: (+ current-block VOTING-PERIOD),
                is-active: true
            }
        )

        ;; Update user merit stats
        (let
            ((current-merit (unwrap! (map-get? user-merit { user: tx-sender }) ERR-NOT-AUTHORIZED)))
            (map-set user-merit
                { user: tx-sender }
                (merge current-merit {
                    artworks-submitted: (+ (get artworks-submitted current-merit) u1),
                    reputation-score: (+ (get reputation-score current-merit) u5)
                })
            )
        )

        ;; Update total artworks counter
        (var-set total-artworks (+ (var-get total-artworks) u1))

        (ok artwork-id)
    )
)

;; Vote on an artwork
(define-public (vote-on-artwork (artwork-id uint) (vote-for bool))
    (let
        ((artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND))
         (voter tx-sender)
         (voting-power (calculate-voting-power voter)))

        ;; Check if voting period is still active
        (asserts! (<= stacks-block-height (get voting-end-block artwork)) ERR-VOTING-CLOSED)
        (asserts! (get is-active artwork) ERR-VOTING-CLOSED)

        ;; Check if user hasn't voted yet
        (asserts! (is-none (map-get? votes { artwork-id: artwork-id, voter: voter })) ERR-ALREADY-VOTED)

        ;; Initialize merit if needed
        (initialize-user-merit voter)

        ;; Record the vote
        (map-set votes
            { artwork-id: artwork-id, voter: voter }
            {
                vote-power: voting-power,
                vote-type: vote-for
            }
        )

        ;; Update artwork vote counts
        (map-set artworks
            { artwork-id: artwork-id }
            (merge artwork {
                votes-for: (if vote-for
                    (+ (get votes-for artwork) voting-power)
                    (get votes-for artwork)),
                votes-against: (if (not vote-for)
                    (+ (get votes-against artwork) voting-power)
                    (get votes-against artwork))
            })
        )

        ;; Update voter merit
        (update-user-merit-vote voter)

        (ok true)
    )
)

;; Finalize artwork voting (can be called by anyone after voting period ends)
(define-public (finalize-artwork (artwork-id uint))
    (let
        ((artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) ERR-ARTWORK-NOT-FOUND))
         (artist (get artist artwork)))

        ;; Check if voting period has ended
        (asserts! (> stacks-block-height (get voting-end-block artwork)) ERR-VOTING-CLOSED)
        (asserts! (get is-active artwork) ERR-ARTWORK-NOT-FOUND)

        ;; Mark artwork as finalized
        (map-set artworks
            { artwork-id: artwork-id }
            (merge artwork { is-active: false })
        )

        ;; If artwork was successful (more votes for than against), reward artist
        (if (> (get votes-for artwork) (get votes-against artwork))
            (let
                ((artist-merit (unwrap! (map-get? user-merit { user: artist }) ERR-NOT-AUTHORIZED)))
                (map-set user-merit
                    { user: artist }
                    (merge artist-merit {
                        successful-submissions: (+ (get successful-submissions artist-merit) u1),
                        reputation-score: (+ (get reputation-score artist-merit) u10)
                    })
                )
                (ok { success: true, votes-for: (get votes-for artwork), votes-against: (get votes-against artwork) })
            )
            (ok { success: false, votes-for: (get votes-for artwork), votes-against: (get votes-against artwork) })
        )
    )
)

;; read only functions

;; Get artwork details
(define-read-only (get-artwork (artwork-id uint))
    (ok (map-get? artworks { artwork-id: artwork-id }))
)

;; Get user merit information
(define-read-only (get-user-merit (user principal))
    (ok (map-get? user-merit { user: user }))
)

;; Get user's vote on specific artwork
(define-read-only (get-vote (artwork-id uint) (voter principal))
    (ok (map-get? votes { artwork-id: artwork-id, voter: voter }))
)

;; Get total number of artworks submitted
(define-read-only (get-total-artworks)
    (ok (var-get total-artworks))
)

;; Check if voting is still active for an artwork
(define-read-only (is-voting-active (artwork-id uint))
    (match (map-get? artworks { artwork-id: artwork-id })
        artwork (ok (and
            (get is-active artwork)
            (<= stacks-block-height (get voting-end-block artwork))
        ))
        (ok false)
    )
)

;; Get voting power for a user
(define-read-only (get-voting-power (user principal))
    (ok (calculate-voting-power user))
)

;; Get artwork results
(define-read-only (get-artwork-results (artwork-id uint))
    (match (map-get? artworks { artwork-id: artwork-id })
        artwork (ok {
            votes-for: (get votes-for artwork),
            votes-against: (get votes-against artwork),
            is-active: (get is-active artwork),
            voting-ended: (> stacks-block-height (get voting-end-block artwork))
        })
        ERR-ARTWORK-NOT-FOUND
    )
)
