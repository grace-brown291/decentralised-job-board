;; Workplace Transparency Smart Contract
;; Manages salary transparency, workplace reporting, and employer reputation
;; Features anonymous feedback, compensation data, and diversity metrics

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-EMPLOYER-EXISTS (err u201))
(define-constant ERR-EMPLOYER-NOT-FOUND (err u202))
(define-constant ERR-REVIEW-NOT-FOUND (err u203))
(define-constant ERR-INVALID-RATING (err u204))
(define-constant ERR-SALARY-DATA-EXISTS (err u205))
(define-constant ERR-INVALID-SALARY-RANGE (err u206))
(define-constant ERR-REPORT-NOT-FOUND (err u207))
(define-constant ERR-INVALID-PERCENTAGE (err u208))

;; Data variables
(define-data-var employer-counter uint u0)
(define-data-var review-counter uint u0)
(define-data-var salary-report-counter uint u0)
(define-data-var diversity-report-counter uint u0)
(define-data-var min-reviews-for-score uint u5)
(define-data-var reputation-decay-rate uint u2)

;; Data structures
(define-map employers
  { employer-id: uint }
  {
    owner: principal,
    company-name: (string-ascii 100),
    industry: (string-ascii 50),
    size: (string-ascii 20),
    location: (string-ascii 100),
    verified: bool,
    overall-rating: uint,
    total-reviews: uint,
    employee-retention-rate: uint,
    last-updated: uint
  }
)

(define-map workplace-reviews
  { review-id: uint }
  {
    employer-id: uint,
    reviewer: principal,
    work-life-balance: uint,
    compensation-fairness: uint,
    career-growth: uint,
    management-quality: uint,
    company-culture: uint,
    diversity-inclusion: uint,
    anonymous: bool,
    employment-status: (string-ascii 20),
    job-title: (string-ascii 100),
    employment-duration: uint,
    submitted-at: uint,
    verified: bool
  }
)

(define-map salary-data
  { report-id: uint }
  {
    employer-id: uint,
    job-title: (string-ascii 100),
    experience-level: (string-ascii 20),
    base-salary: uint,
    bonus-amount: uint,
    stock-options: bool,
    other-benefits: (string-ascii 200),
    location: (string-ascii 100),
    currency: (string-ascii 10),
    reported-at: uint,
    verified: bool,
    reporter: principal
  }
)

(define-map diversity-reports
  { report-id: uint }
  {
    employer-id: uint,
    gender-distribution: {
      male-percentage: uint,
      female-percentage: uint,
      non-binary-percentage: uint,
      undisclosed-percentage: uint
    },
    ethnicity-diversity-score: uint,
    age-distribution: {
      under-30: uint,
      between-30-50: uint,
      over-50: uint
    },
    leadership-diversity: uint,
    pay-gap-metrics: {
      gender-pay-gap: uint,
      ethnicity-pay-gap: uint
    },
    reporting-period: (string-ascii 20),
    submitted-at: uint,
    verified-by: (optional principal)
  }
)

(define-map negotiation-data
  { employer-id: uint, job-title: (string-ascii 100) }
  {
    market-rate-min: uint,
    market-rate-max: uint,
    negotiation-success-rate: uint,
    average-increase-percentage: uint,
    common-negotiation-points: (list 5 (string-ascii 100)),
    last-updated: uint
  }
)

(define-map reputation-scores
  { employer-id: uint }
  {
    transparency-score: uint,
    fairness-score: uint,
    growth-score: uint,
    culture-score: uint,
    overall-score: uint,
    score-breakdown: {
      positive-reviews: uint,
      negative-reviews: uint,
      neutral-reviews: uint
    },
    calculated-at: uint
  }
)

;; Public functions

;; Register a new employer profile
(define-public (register-employer
  (company-name (string-ascii 100))
  (industry (string-ascii 50))
  (size (string-ascii 20))
  (location (string-ascii 100))
)
  (let
    (
      (employer-id (+ (var-get employer-counter) u1))
      (caller tx-sender)
    )
    (asserts! (is-none (get-employer-by-owner caller)) ERR-EMPLOYER-EXISTS)
    
    (map-set employers
      { employer-id: employer-id }
      {
        owner: caller,
        company-name: company-name,
        industry: industry,
        size: size,
        location: location,
        verified: false,
        overall-rating: u0,
        total-reviews: u0,
        employee-retention-rate: u0,
        last-updated: stacks-block-height
      }
    )
    
    (var-set employer-counter employer-id)
    (ok employer-id)
  )
)

;; Submit workplace review with detailed ratings
(define-public (submit-workplace-review
  (employer-id uint)
  (work-life-balance uint)
  (compensation-fairness uint)
  (career-growth uint)
  (management-quality uint)
  (company-culture uint)
  (diversity-inclusion uint)
  (anonymous bool)
  (employment-status (string-ascii 20))
  (job-title (string-ascii 100))
  (employment-duration uint)
)
  (let
    (
      (review-id (+ (var-get review-counter) u1))
      (employer (unwrap! (map-get? employers { employer-id: employer-id }) ERR-EMPLOYER-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (validate-ratings (list work-life-balance compensation-fairness career-growth management-quality company-culture diversity-inclusion)) ERR-INVALID-RATING)
    
    (map-set workplace-reviews
      { review-id: review-id }
      {
        employer-id: employer-id,
        reviewer: caller,
        work-life-balance: work-life-balance,
        compensation-fairness: compensation-fairness,
        career-growth: career-growth,
        management-quality: management-quality,
        company-culture: company-culture,
        diversity-inclusion: diversity-inclusion,
        anonymous: anonymous,
        employment-status: employment-status,
        job-title: job-title,
        employment-duration: employment-duration,
        submitted-at: stacks-block-height,
        verified: false
      }
    )
    
    (var-set review-counter review-id)
    (update-employer-rating employer-id)
    (ok review-id)
  )
)

;; Submit salary transparency data
(define-public (submit-salary-data
  (employer-id uint)
  (job-title (string-ascii 100))
  (experience-level (string-ascii 20))
  (base-salary uint)
  (bonus-amount uint)
  (stock-options bool)
  (other-benefits (string-ascii 200))
  (location (string-ascii 100))
  (currency (string-ascii 10))
)
  (let
    (
      (report-id (+ (var-get salary-report-counter) u1))
      (employer (unwrap! (map-get? employers { employer-id: employer-id }) ERR-EMPLOYER-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (> base-salary u0) ERR-INVALID-SALARY-RANGE)
    
    (map-set salary-data
      { report-id: report-id }
      {
        employer-id: employer-id,
        job-title: job-title,
        experience-level: experience-level,
        base-salary: base-salary,
        bonus-amount: bonus-amount,
        stock-options: stock-options,
        other-benefits: other-benefits,
        location: location,
        currency: currency,
        reported-at: stacks-block-height,
        verified: false,
        reporter: caller
      }
    )
    
    (var-set salary-report-counter report-id)
    (update-negotiation-data employer-id job-title base-salary)
    (ok report-id)
  )
)

;; Submit diversity and inclusion report
(define-public (submit-diversity-report
  (employer-id uint)
  (male-percentage uint)
  (female-percentage uint)
  (non-binary-percentage uint)
  (undisclosed-percentage uint)
  (ethnicity-diversity-score uint)
  (under-30 uint)
  (between-30-50 uint)
  (over-50 uint)
  (leadership-diversity uint)
  (gender-pay-gap uint)
  (ethnicity-pay-gap uint)
  (reporting-period (string-ascii 20))
)
  (let
    (
      (report-id (+ (var-get diversity-report-counter) u1))
      (employer (unwrap! (map-get? employers { employer-id: employer-id }) ERR-EMPLOYER-NOT-FOUND))
      (caller tx-sender)
      (total-gender (+ (+ male-percentage female-percentage) (+ non-binary-percentage undisclosed-percentage)))
      (total-age (+ (+ under-30 between-30-50) over-50))
    )
    (asserts! (is-eq caller (get owner employer)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq total-gender u100) ERR-INVALID-PERCENTAGE)
    (asserts! (is-eq total-age u100) ERR-INVALID-PERCENTAGE)
    (asserts! (and (>= ethnicity-diversity-score u0) (<= ethnicity-diversity-score u100)) ERR-INVALID-RATING)
    
    (map-set diversity-reports
      { report-id: report-id }
      {
        employer-id: employer-id,
        gender-distribution: {
          male-percentage: male-percentage,
          female-percentage: female-percentage,
          non-binary-percentage: non-binary-percentage,
          undisclosed-percentage: undisclosed-percentage
        },
        ethnicity-diversity-score: ethnicity-diversity-score,
        age-distribution: {
          under-30: under-30,
          between-30-50: between-30-50,
          over-50: over-50
        },
        leadership-diversity: leadership-diversity,
        pay-gap-metrics: {
          gender-pay-gap: gender-pay-gap,
          ethnicity-pay-gap: ethnicity-pay-gap
        },
        reporting-period: reporting-period,
        submitted-at: stacks-block-height,
        verified-by: none
      }
    )
    
    (var-set diversity-report-counter report-id)
    (ok report-id)
  )
)

;; Calculate and update employer reputation score
(define-public (calculate-reputation-score (employer-id uint))
  (let
    (
      (employer (unwrap! (map-get? employers { employer-id: employer-id }) ERR-EMPLOYER-NOT-FOUND))
      (reviews (get-employer-reviews employer-id))
      (transparency-score (calculate-transparency-score employer-id))
      (fairness-score (calculate-fairness-score employer-id))
      (growth-score (calculate-growth-score employer-id))
      (culture-score (calculate-culture-score employer-id))
      (overall-score (/ (+ (+ transparency-score fairness-score) (+ growth-score culture-score)) u4))
    )
    (asserts! (>= (get total-reviews employer) (var-get min-reviews-for-score)) ERR-INVALID-RATING)
    
    (map-set reputation-scores
      { employer-id: employer-id }
      {
        transparency-score: transparency-score,
        fairness-score: fairness-score,
        growth-score: growth-score,
        culture-score: culture-score,
        overall-score: overall-score,
        score-breakdown: {
          positive-reviews: (count-positive-reviews employer-id),
          negative-reviews: (count-negative-reviews employer-id),
          neutral-reviews: (count-neutral-reviews employer-id)
        },
        calculated-at: stacks-block-height
      }
    )
    
    (ok overall-score)
  )
)

;; Verify salary data submission
(define-public (verify-salary-data (report-id uint))
  (let
    (
      (salary-report (unwrap! (map-get? salary-data { report-id: report-id }) ERR-REPORT-NOT-FOUND))
      (employer (unwrap! (map-get? employers { employer-id: (get employer-id salary-report) }) ERR-EMPLOYER-NOT-FOUND))
      (caller tx-sender)
    )
    (asserts! (is-eq caller (get owner employer)) ERR-NOT-AUTHORIZED)
    
    (map-set salary-data
      { report-id: report-id }
      (merge salary-report { verified: true })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get employer details by ID
(define-read-only (get-employer (employer-id uint))
  (map-get? employers { employer-id: employer-id })
)

;; Get workplace review by ID
(define-read-only (get-workplace-review (review-id uint))
  (map-get? workplace-reviews { review-id: review-id })
)

;; Get salary data by report ID
(define-read-only (get-salary-data (report-id uint))
  (map-get? salary-data { report-id: report-id })
)

;; Get diversity report by ID
(define-read-only (get-diversity-report (report-id uint))
  (map-get? diversity-reports { report-id: report-id })
)

;; Get employer reputation scores
(define-read-only (get-reputation-scores (employer-id uint))
  (map-get? reputation-scores { employer-id: employer-id })
)

;; Get negotiation data for job title
(define-read-only (get-negotiation-data (employer-id uint) (job-title (string-ascii 100)))
  (map-get? negotiation-data { employer-id: employer-id, job-title: job-title })
)

;; Get average salary for role and experience level
(define-read-only (get-average-salary (job-title (string-ascii 100)) (experience-level (string-ascii 20)))
  (calculate-average-salary job-title experience-level)
)

;; Private functions

;; Validate that all ratings are within valid range (1-5)
(define-private (validate-ratings (ratings (list 10 uint)))
  (fold and (map is-valid-rating ratings) true)
)

;; Check if individual rating is valid
(define-private (is-valid-rating (rating uint))
  (and (>= rating u1) (<= rating u5))
)

;; Update employer's overall rating based on new review
(define-private (update-employer-rating (employer-id uint))
  (let
    (
      (employer (unwrap-panic (map-get? employers { employer-id: employer-id })))
      (new-total-reviews (+ (get total-reviews employer) u1))
      (average-rating (calculate-average-employer-rating employer-id))
    )
    (map-set employers
      { employer-id: employer-id }
      (merge employer {
        total-reviews: new-total-reviews,
        overall-rating: average-rating,
        last-updated: stacks-block-height
      })
    )
  )
)

;; Calculate average rating for employer
(define-private (calculate-average-employer-rating (employer-id uint))
  ;; Simplified calculation - in real implementation would iterate through all reviews
  u75
)

;; Update negotiation data with new salary information
(define-private (update-negotiation-data (employer-id uint) (job-title (string-ascii 100)) (salary uint))
  (let
    (
      (existing-data (map-get? negotiation-data { employer-id: employer-id, job-title: job-title }))
    )
    (match existing-data
      data (map-set negotiation-data
        { employer-id: employer-id, job-title: job-title }
        (merge data {
          market-rate-min: (min-uint (get market-rate-min data) salary),
          market-rate-max: (max-uint (get market-rate-max data) salary),
          last-updated: stacks-block-height
        })
      )
      (map-set negotiation-data
        { employer-id: employer-id, job-title: job-title }
        {
          market-rate-min: salary,
          market-rate-max: salary,
          negotiation-success-rate: u50,
          average-increase-percentage: u10,
          common-negotiation-points: (list "salary" "vacation" "remote-work" "equity" "benefits"),
          last-updated: stacks-block-height
        }
      )
    )
  )
)

;; Calculate transparency score based on data submissions
(define-private (calculate-transparency-score (employer-id uint))
  ;; Simplified score - real implementation would check salary data submissions, diversity reports, etc.
  u80
)

;; Calculate fairness score based on compensation and review data
(define-private (calculate-fairness-score (employer-id uint))
  ;; Simplified score - real implementation would analyze compensation fairness ratings
  u75
)

;; Calculate growth score based on career development ratings
(define-private (calculate-growth-score (employer-id uint))
  ;; Simplified score - real implementation would analyze career growth ratings
  u70
)

;; Calculate culture score based on workplace review ratings
(define-private (calculate-culture-score (employer-id uint))
  ;; Simplified score - real implementation would analyze culture and management ratings
  u85
)

;; Count positive reviews (rating >= 4)
(define-private (count-positive-reviews (employer-id uint))
  ;; Simplified count - real implementation would iterate through reviews
  u12
)

;; Count negative reviews (rating <= 2)
(define-private (count-negative-reviews (employer-id uint))
  ;; Simplified count - real implementation would iterate through reviews
  u3
)

;; Count neutral reviews (rating = 3)
(define-private (count-neutral-reviews (employer-id uint))
  ;; Simplified count - real implementation would iterate through reviews
  u5
)

;; Get employer by owner principal
(define-private (get-employer-by-owner (owner principal))
  (fold find-employer-by-owner (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10) none)
)

;; Helper function to find employer by owner
(define-private (find-employer-by-owner (employer-id uint) (found (optional uint)))
  (if (is-some found)
    found
    (match (map-get? employers { employer-id: employer-id })
      employer (if (is-eq (get owner employer) tx-sender) (some employer-id) none)
      none
    )
  )
)

;; Get all reviews for an employer (simplified)
(define-private (get-employer-reviews (employer-id uint))
  ;; Simplified function - real implementation would return list of reviews
  (list)
)

;; Calculate average salary for specific role and experience level
(define-private (calculate-average-salary (job-title (string-ascii 100)) (experience-level (string-ascii 20)))
  ;; Simplified calculation - real implementation would analyze all salary data
  u75000
)

;; Helper function for minimum of two uints
(define-private (min-uint (a uint) (b uint))
  (if (<= a b) a b)
)

;; Helper function for maximum of two uints
(define-private (max-uint (a uint) (b uint))
  (if (>= a b) a b)
)

;; title: workplace-transparency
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

