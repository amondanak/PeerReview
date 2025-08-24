
;; title: PeerReview
;; version: 1.0.0
;; summary: A decentralized peer review and publication decision voting system
;; description: Smart contract for managing academic peer review processes with transparent voting

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_PAPER_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_VOTED (err u102))
(define-constant ERR_VOTING_CLOSED (err u103))
(define-constant ERR_INVALID_VOTE (err u104))
(define-constant ERR_NOT_REVIEWER (err u105))
(define-constant ERR_ALREADY_FINALIZED (err u106))

;; Vote options
(define-constant VOTE_ACCEPT u1)
(define-constant VOTE_REJECT u2)
(define-constant VOTE_REVISE u3)

;; Paper status
(define-constant STATUS_UNDER_REVIEW u1)
(define-constant STATUS_ACCEPTED u2)
(define-constant STATUS_REJECTED u3)
(define-constant STATUS_NEEDS_REVISION u4)

;; data vars
(define-data-var next-paper-id uint u1)

;; data maps
;; Store paper information
(define-map papers uint {
    title: (string-ascii 200),
    author: principal,
    status: uint,
    votes-accept: uint,
    votes-reject: uint,
    votes-revise: uint,
    total-reviewers: uint,
    voting-deadline: uint
})

;; Store authorized reviewers for each paper
(define-map paper-reviewers {paper-id: uint, reviewer: principal} bool)

;; Track individual votes to prevent double voting
(define-map reviewer-votes {paper-id: uint, reviewer: principal} uint)

;; Store reviewer information
(define-map reviewers principal {
    is-active: bool,
    papers-reviewed: uint,
    reputation-score: uint
})

;; public functions

;; Submit a new paper for review
(define-public (submit-paper (title (string-ascii 200)) (reviewer-list (list 10 principal)) (voting-duration uint))
    (let (
        (paper-id (var-get next-paper-id))
        (deadline (+ block-height voting-duration))
    )
        (try! (fold add-reviewer-to-paper reviewer-list (ok {paper-id: paper-id, success: true})))
        (map-set papers paper-id {
            title: title,
            author: tx-sender,
            status: STATUS_UNDER_REVIEW,
            votes-accept: u0,
            votes-reject: u0,
            votes-revise: u0,
            total-reviewers: (len reviewer-list),
            voting-deadline: deadline
        })
        (var-set next-paper-id (+ paper-id u1))
        (ok paper-id)
    )
)

;; Add reviewer to specific paper (helper function for fold)
(define-private (add-reviewer-to-paper (reviewer principal) (prev-result (response {paper-id: uint, success: bool} uint)))
    (match prev-result
        success-data 
            (begin
                (map-set paper-reviewers {paper-id: (get paper-id success-data), reviewer: reviewer} true)
                (ok success-data)
            )
        error-val (err error-val)
    )
)

;; Register as a reviewer (anyone can register)
(define-public (register-reviewer)
    (ok (map-set reviewers tx-sender {
        is-active: true,
        papers-reviewed: u0,
        reputation-score: u100
    }))
)

;; Vote on a paper (only authorized reviewers)
(define-public (vote-on-paper (paper-id uint) (vote uint))
    (let (
        (paper (unwrap! (map-get? papers paper-id) ERR_PAPER_NOT_FOUND))
        (reviewer tx-sender)
    )
        ;; Check if reviewer is authorized for this paper
        (asserts! (default-to false (map-get? paper-reviewers {paper-id: paper-id, reviewer: reviewer})) ERR_NOT_REVIEWER)
        
        ;; Check if voting is still open
        (asserts! (< block-height (get voting-deadline paper)) ERR_VOTING_CLOSED)
        
        ;; Check if already voted
        (asserts! (is-none (map-get? reviewer-votes {paper-id: paper-id, reviewer: reviewer})) ERR_ALREADY_VOTED)
        
        ;; Validate vote option
        (asserts! (or (is-eq vote VOTE_ACCEPT) (or (is-eq vote VOTE_REJECT) (is-eq vote VOTE_REVISE))) ERR_INVALID_VOTE)
        
        ;; Record the vote
        (map-set reviewer-votes {paper-id: paper-id, reviewer: reviewer} vote)
        
        ;; Update vote counts
        (if (is-eq vote VOTE_ACCEPT)
            (map-set papers paper-id (merge paper {votes-accept: (+ (get votes-accept paper) u1)}))
            (if (is-eq vote VOTE_REJECT)
                (map-set papers paper-id (merge paper {votes-reject: (+ (get votes-reject paper) u1)}))
                (map-set papers paper-id (merge paper {votes-revise: (+ (get votes-revise paper) u1)}))
            )
        )
        
        ;; Update reviewer stats
        (match (map-get? reviewers reviewer)
            reviewer-data (map-set reviewers reviewer (merge reviewer-data {
                papers-reviewed: (+ (get papers-reviewed reviewer-data) u1)
            }))
            (map-set reviewers reviewer {
                is-active: true,
                papers-reviewed: u1,
                reputation-score: u100
            })
        )
        
        (ok true)
    )
)

;; Finalize paper status based on votes (can be called by anyone after voting deadline)
(define-public (finalize-paper (paper-id uint))
    (let (
        (paper (unwrap! (map-get? papers paper-id) ERR_PAPER_NOT_FOUND))
    )
        ;; Check if voting period has ended
        (asserts! (>= block-height (get voting-deadline paper)) ERR_VOTING_CLOSED)
        
        ;; Only finalize if still under review
        (asserts! (is-eq (get status paper) STATUS_UNDER_REVIEW) ERR_ALREADY_FINALIZED)
        
        (let (
            (accept-votes (get votes-accept paper))
            (reject-votes (get votes-reject paper))
            (revise-votes (get votes-revise paper))
            (total-votes (+ accept-votes (+ reject-votes revise-votes)))
            (majority-threshold (/ (get total-reviewers paper) u2))
        )
            ;; Determine final status based on majority vote
            (let (
                (final-status 
                    (if (> accept-votes majority-threshold)
                        STATUS_ACCEPTED
                        (if (> reject-votes majority-threshold)
                            STATUS_REJECTED
                            STATUS_NEEDS_REVISION
                        )
                    )
                )
            )
                (map-set papers paper-id (merge paper {status: final-status}))
                (ok final-status)
            )
        )
    )
)

;; read only functions

;; Get paper information
(define-read-only (get-paper (paper-id uint))
    (map-get? papers paper-id)
)

;; Get reviewer information
(define-read-only (get-reviewer-info (reviewer principal))
    (map-get? reviewers reviewer)
)

;; Check if address is authorized reviewer for specific paper
(define-read-only (is-authorized-reviewer (paper-id uint) (reviewer principal))
    (default-to false (map-get? paper-reviewers {paper-id: paper-id, reviewer: reviewer}))
)

;; Get vote for specific reviewer and paper
(define-read-only (get-reviewer-vote (paper-id uint) (reviewer principal))
    (map-get? reviewer-votes {paper-id: paper-id, reviewer: reviewer})
)

;; Get current paper ID counter
(define-read-only (get-next-paper-id)
    (var-get next-paper-id)
)

;; Check if voting is still open for a paper
(define-read-only (is-voting-open (paper-id uint))
    (match (map-get? papers paper-id)
        paper (< block-height (get voting-deadline paper))
        false
    )
)

;; Get voting results summary
(define-read-only (get-voting-summary (paper-id uint))
    (match (map-get? papers paper-id)
        paper (ok {
            title: (get title paper),
            status: (get status paper),
            votes-accept: (get votes-accept paper),
            votes-reject: (get votes-reject paper),
            votes-revise: (get votes-revise paper),
            total-reviewers: (get total-reviewers paper),
            voting-deadline: (get voting-deadline paper),
            is-open: (< block-height (get voting-deadline paper))
        })
        ERR_PAPER_NOT_FOUND
    )
)

;; private functions
;;

