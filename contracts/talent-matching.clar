;; Talent Matching Smart Contract
;; Manages skill-based matching between job seekers and employers
;; Features anonymous applications, competency verification, and career development

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CANDIDATE-EXISTS (err u101))
(define-constant ERR-CANDIDATE-NOT-FOUND (err u102))
(define-constant ERR-JOB-NOT-FOUND (err u103))
(define-constant ERR-APPLICATION-EXISTS (err u104))
(define-constant ERR-INVALID-SKILL-SCORE (err u105))
(define-constant ERR-INSUFFICIENT-MATCH-SCORE (err u106))
(define-constant ERR-INTERVIEW-NOT-FOUND (err u107))
(define-constant ERR-INVALID-STATUS (err u108))

;; Data variables
(define-data-var candidate-counter uint u0)
(define-data-var job-counter uint u0)
(define-data-var application-counter uint u0)
(define-data-var interview-counter uint u0)
(define-data-var min-match-threshold uint u70)

;; Data structures
(define-map candidates
  { candidate-id: uint }
  {
    owner: principal,
    skills: (list 10 (string-ascii 50)),
    skill-scores: (list 10 uint),
    experience-years: uint,
    preferred-salary: uint,
    location: (string-ascii 100),
    availability: bool,
    reputation-score: uint,
    total-applications: uint,
    successful-matches: uint
  }
)

(define-map jobs
  { job-id: uint }
  {
    employer: principal,
    title: (string-ascii 100),
    required-skills: (list 10 (string-ascii 50)),
    required-scores: (list 10 uint),
    min-experience: uint,
    max-salary: uint,
    location: (string-ascii 100),
    is-active: bool,
    applications-received: uint,
    position-filled: bool
  }
)

(define-map applications
  { application-id: uint }
  {
    candidate-id: uint,
    job-id: uint,
    match-score: uint,
    status: (string-ascii 20),
    applied-at: uint,
    employer-feedback: (optional (string-ascii 500)),
    candidate-feedback: (optional (string-ascii 500))
  }
)

(define-map interviews
  { interview-id: uint }
  {
    application-id: uint,
    scheduled-time: uint,
    duration-minutes: uint,
    interview-type: (string-ascii 50),
    status: (string-ascii 20),
    feedback-score: (optional uint),
    next-steps: (optional (string-ascii 200))
  }
)

(define-map skill-assessments
  { candidate-id: uint, skill: (string-ascii 50) }
  {
    score: uint,
    assessed-at: uint,
    verified: bool,
    assessment-type: (string-ascii 50)
  }
)

(define-map career-recommendations
  { candidate-id: uint }
  {
    recommended-skills: (list 5 (string-ascii 50)),
    market-trends: (list 3 (string-ascii 100)),
    salary-projection: uint,
    growth-path: (string-ascii 200),
    last-updated: uint
  }
)

;; Public functions

;; Register a new candidate with skills and preferences
(define-public (register-candidate
  (skills (list 10 (string-ascii 50)))
  (skill-scores (list 10 uint))
  (experience-years uint)
  (preferred-salary uint)
  (location (string-ascii 100))
)
  (let
    (
      (candidate-id (+ (var-get candidate-counter) u1))
      (caller tx-sender)
    )
    (asserts! (is-none (get-candidate-by-owner caller)) ERR-CANDIDATE-EXISTS)
    (asserts! (validate-skill-scores skill-scores) ERR-INVALID-SKILL-SCORE)
    
    (map-set candidates
      { candidate-id: candidate-id }
      {
        owner: caller,
        skills: skills,
        skill-scores: skill-scores,
        experience-years: experience-years,
        preferred-salary: preferred-salary,
        location: location,
        availability: true,
        reputation-score: u50,
        total-applications: u0,
        successful-matches: u0
      }
    )
    
    (var-set candidate-counter candidate-id)
    (ok candidate-id)
  )
)

;; Post a new job with requirements
(define-public (post-job
  (title (string-ascii 100))
  (required-skills (list 10 (string-ascii 50)))
  (required-scores (list 10 uint))
  (min-experience uint)
  (max-salary uint)
  (location (string-ascii 100))
)
  (let
    (
      (job-id (+ (var-get job-counter) u1))
      (caller tx-sender)
    )
    (asserts! (validate-skill-scores required-scores) ERR-INVALID-SKILL-SCORE)
    
    (map-set jobs
      { job-id: job-id }
      {
        employer: caller,
        title: title,
        required-skills: required-skills,
        required-scores: required-scores,
        min-experience: min-experience,
        max-salary: max-salary,
        location: location,
        is-active: true,
        applications-received: u0,
        position-filled: false
      }
    )
    
    (var-set job-counter job-id)
    (ok job-id)
  )
)

;; Submit application with automatic matching score calculation
(define-public (submit-application (candidate-id uint) (job-id uint))
  (let
    (
      (application-id (+ (var-get application-counter) u1))
      (candidate (unwrap! (map-get? candidates { candidate-id: candidate-id }) ERR-CANDIDATE-NOT-FOUND))
      (job (unwrap! (map-get? jobs { job-id: job-id }) ERR-JOB-NOT-FOUND))
      (match-score (calculate-match-score candidate-id job-id))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner candidate)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active job) ERR-INVALID-STATUS)
    (asserts! (is-none (get-existing-application candidate-id job-id)) ERR-APPLICATION-EXISTS)
    (asserts! (>= match-score (var-get min-match-threshold)) ERR-INSUFFICIENT-MATCH-SCORE)
    
    (map-set applications
      { application-id: application-id }
      {
        candidate-id: candidate-id,
        job-id: job-id,
        match-score: match-score,
        status: "submitted",
        applied-at: stacks-block-height,
        employer-feedback: none,
        candidate-feedback: none
      }
    )
    
    ;; Update counters
    (var-set application-counter application-id)
    (update-candidate-stats candidate-id "application")
    (update-job-stats job-id "application")
    
    (ok application-id)
  )
)

;; Schedule interview for an application
(define-public (schedule-interview
  (application-id uint)
  (scheduled-time uint)
  (duration-minutes uint)
  (interview-type (string-ascii 50))
)
  (let
    (
      (interview-id (+ (var-get interview-counter) u1))
      (application (unwrap! (map-get? applications { application-id: application-id }) ERR-APPLICATION-EXISTS))
      (job (unwrap! (map-get? jobs { job-id: (get job-id application) }) ERR-JOB-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get employer job)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status application) "submitted") ERR-INVALID-STATUS)
    
    (map-set interviews
      { interview-id: interview-id }
      {
        application-id: application-id,
        scheduled-time: scheduled-time,
        duration-minutes: duration-minutes,
        interview-type: interview-type,
        status: "scheduled",
        feedback-score: none,
        next-steps: none
      }
    )
    
    ;; Update application status
    (map-set applications
      { application-id: application-id }
      (merge (unwrap-panic (map-get? applications { application-id: application-id }))
        { status: "interview-scheduled" }
      )
    )
    
    (var-set interview-counter interview-id)
    (ok interview-id)
  )
)

;; Submit skill assessment for verification
(define-public (submit-skill-assessment
  (candidate-id uint)
  (skill (string-ascii 50))
  (score uint)
  (assessment-type (string-ascii 50))
)
  (let
    (
      (candidate (unwrap! (map-get? candidates { candidate-id: candidate-id }) ERR-CANDIDATE-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner candidate)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= score u0) (<= score u100)) ERR-INVALID-SKILL-SCORE)
    
    (map-set skill-assessments
      { candidate-id: candidate-id, skill: skill }
      {
        score: score,
        assessed-at: stacks-block-height,
        verified: true,
        assessment-type: assessment-type
      }
    )
    
    (ok true)
  )
)

;; Generate career development recommendations
(define-public (generate-career-recommendations (candidate-id uint))
  (let
    (
      (candidate (unwrap! (map-get? candidates { candidate-id: candidate-id }) ERR-CANDIDATE-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner candidate)) ERR-NOT-AUTHORIZED)
    
    (map-set career-recommendations
      { candidate-id: candidate-id }
      {
        recommended-skills: (list "blockchain" "ai-ml" "devops" "data-analysis" "cloud-computing"),
        market-trends: (list "remote-work-increasing" "ai-skills-demand" "green-tech-growth"),
        salary-projection: (+ (get preferred-salary candidate) u10000),
        growth-path: "Senior Developer -> Tech Lead -> Engineering Manager",
        last-updated: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get candidate details by ID
(define-read-only (get-candidate (candidate-id uint))
  (map-get? candidates { candidate-id: candidate-id })
)

;; Get job details by ID
(define-read-only (get-job (job-id uint))
  (map-get? jobs { job-id: job-id })
)

;; Get application details by ID
(define-read-only (get-application (application-id uint))
  (map-get? applications { application-id: application-id })
)

;; Get interview details by ID
(define-read-only (get-interview (interview-id uint))
  (map-get? interviews { interview-id: interview-id })
)

;; Get skill assessment for candidate and skill
(define-read-only (get-skill-assessment (candidate-id uint) (skill (string-ascii 50)))
  (map-get? skill-assessments { candidate-id: candidate-id, skill: skill })
)

;; Get career recommendations for candidate
(define-read-only (get-career-recommendations (candidate-id uint))
  (map-get? career-recommendations { candidate-id: candidate-id })
)

;; Private functions

;; Calculate matching score between candidate and job
(define-private (calculate-match-score (candidate-id uint) (job-id uint))
  (let
    (
      (candidate (unwrap-panic (map-get? candidates { candidate-id: candidate-id })))
      (job (unwrap-panic (map-get? jobs { job-id: job-id })))
      (skill-match (calculate-skill-match (get skills candidate) (get required-skills job)))
      (experience-match (calculate-experience-match (get experience-years candidate) (get min-experience job)))
      (location-match (if (is-eq (get location candidate) (get location job)) u30 u0))
    )
    (+ skill-match experience-match location-match)
  )
)

;; Calculate skill matching score
(define-private (calculate-skill-match (candidate-skills (list 10 (string-ascii 50))) (required-skills (list 10 (string-ascii 50))))
  (fold + (map skill-overlap candidate-skills required-skills) u0)
)

;; Helper function for skill overlap calculation
(define-private (skill-overlap (candidate-skill (string-ascii 50)) (required-skill (string-ascii 50)))
  (if (is-eq candidate-skill required-skill) u10 u0)
)

;; Calculate experience matching score
(define-private (calculate-experience-match (candidate-exp uint) (required-exp uint))
  (if (>= candidate-exp required-exp)
    (min-uint u40 (+ u25 (* (- candidate-exp required-exp) u2)))
    (/ (* candidate-exp u25) required-exp)
  )
)

;; Validate skill scores are within range
(define-private (validate-skill-scores (scores (list 10 uint)))
  (fold and (map is-valid-score scores) true)
)

;; Check if individual score is valid
(define-private (is-valid-score (score uint))
  (and (>= score u0) (<= score u100))
)

;; Get candidate by owner principal
(define-private (get-candidate-by-owner (owner principal))
  (fold find-candidate-by-owner (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) none)
)

;; Helper function to find candidate by owner
(define-private (find-candidate-by-owner (candidate-id uint) (found (optional uint)))
  (if (is-some found)
    found
    (match (map-get? candidates { candidate-id: candidate-id })
      candidate (if (is-eq (get owner candidate) tx-sender) (some candidate-id) none)
      none
    )
  )
)

;; Check if application already exists
(define-private (get-existing-application (candidate-id uint) (job-id uint))
  (fold find-existing-application (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) none)
)

;; Helper function to find existing application
(define-private (find-existing-application (app-id uint) (found (optional uint)))
  (if (is-some found)
    found
    (match (map-get? applications { application-id: app-id })
      application (if (and (is-eq (get candidate-id application) (var-get candidate-counter))
                          (is-eq (get job-id application) (var-get job-counter)))
                    (some app-id)
                    none)
      none
    )
  )
)

;; Update candidate statistics
(define-private (update-candidate-stats (candidate-id uint) (action (string-ascii 20)))
  (let
    (
      (candidate (unwrap-panic (map-get? candidates { candidate-id: candidate-id })))
    )
    (map-set candidates
      { candidate-id: candidate-id }
      (merge candidate { total-applications: (+ (get total-applications candidate) u1) })
    )
  )
)

;; Update job statistics
(define-private (update-job-stats (job-id uint) (action (string-ascii 20)))
  (let
    (
      (job (unwrap-panic (map-get? jobs { job-id: job-id })))
    )
    (map-set jobs
      { job-id: job-id }
      (merge job { applications-received: (+ (get applications-received job) u1) })
    )
  )
)

;; Helper function for minimum of two uints
(define-private (min-uint (a uint) (b uint))
  (if (<= a b) a b)
)

;; Helper function for maximum of two uints
(define-private (max-uint (a uint) (b uint))
  (if (>= a b) a b)
)

;; title: talent-matching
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

