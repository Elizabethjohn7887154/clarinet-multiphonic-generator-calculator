
;; title: acoustic-calculation-and-prediction
;; version: 1.0.0
;; summary: Calculates theoretical multiphonics from physical modeling of clarinet acoustics
;; description: This contract handles acoustic modeling, physical calculations, and multiphonic
;;              predictions based on clarinet bore physics, tone hole interactions, and harmonic analysis.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Maximum values for validation
(define-constant max-pitch u127)
(define-constant max-stability u100)
(define-constant max-volume u100)
(define-constant max-fingerings u1000)

;; data vars
(define-data-var total-multiphonics uint u0)
(define-data-var total-fingerings uint u0)
(define-data-var calculation-counter uint u0)

;; data maps

;; Store multiphonic predictions with their acoustic properties
(define-map multiphonic-predictions
  { multiphonic-id: uint }
  {
    pitch-1: uint,
    pitch-2: uint,
    pitch-3: (optional uint),
    stability-score: uint,
    volume-level: uint,
    harmonic-distance: uint,
    validated: bool,
    creator: principal
  }
)

;; Store fingering combinations for each multiphonic
(define-map fingering-combinations
  { fingering-id: uint }
  {
    multiphonic-id: uint,
    left-hand: uint,
    right-hand: uint,
    register-key: bool,
    embouchure-pressure: uint,
    acoustic-rank: uint,
    ease-of-production: uint
  }
)

;; Map fingering to multiphonic for reverse lookup
(define-map fingering-to-multiphonic
  { left-hand: uint, right-hand: uint, register-key: bool }
  { multiphonic-id: uint }
)

;; Store acoustic analysis results
(define-map acoustic-analysis
  { analysis-id: uint }
  {
    bore-resonance: uint,
    tone-hole-coupling: uint,
    harmonic-series: (list 5 uint),
    predicted-stability: uint,
    spectral-centroid: uint
  }
)

;; Validation database from literature
(define-map literature-database
  { multiphonic-id: uint }
  {
    source: (string-ascii 100),
    composer: (string-ascii 50),
    verified: bool,
    performance-notes: (string-ascii 200)
  }
)

;; public functions

;; Calculate and store a new multiphonic prediction
(define-public (calculate-multiphonic (pitch-1 uint) (pitch-2 uint) (pitch-3 (optional uint)))
  (let
    (
      (multiphonic-id (+ (var-get total-multiphonics) u1))
      (stability (calculate-stability-score pitch-1 pitch-2 pitch-3))
      (volume (calculate-volume-level pitch-1 pitch-2))
      (harmonic-dist (calculate-harmonic-distance pitch-1 pitch-2))
    )
    (asserts! (and (<= pitch-1 max-pitch) (<= pitch-2 max-pitch)) err-invalid-params)
    (asserts! (<= stability max-stability) err-invalid-params)
    
    (map-set multiphonic-predictions
      { multiphonic-id: multiphonic-id }
      {
        pitch-1: pitch-1,
        pitch-2: pitch-2,
        pitch-3: pitch-3,
        stability-score: stability,
        volume-level: volume,
        harmonic-distance: harmonic-dist,
        validated: false,
        creator: tx-sender
      }
    )
    (var-set total-multiphonics multiphonic-id)
    (ok multiphonic-id)
  )
)

;; Generate and store fingering combination
(define-public (generate-fingering (multiphonic-id uint) (left-hand uint) (right-hand uint) 
                                   (register-key bool) (embouchure uint))
  (let
    (
      (fingering-id (+ (var-get total-fingerings) u1))
      (acoustic-rank (calculate-acoustic-rank left-hand right-hand))
      (ease (calculate-ease-of-production left-hand right-hand register-key))
    )
    (asserts! (is-some (map-get? multiphonic-predictions { multiphonic-id: multiphonic-id })) err-not-found)
    (asserts! (<= embouchure u10) err-invalid-params)
    
    (map-set fingering-combinations
      { fingering-id: fingering-id }
      {
        multiphonic-id: multiphonic-id,
        left-hand: left-hand,
        right-hand: right-hand,
        register-key: register-key,
        embouchure-pressure: embouchure,
        acoustic-rank: acoustic-rank,
        ease-of-production: ease
      }
    )
    
    (map-set fingering-to-multiphonic
      { left-hand: left-hand, right-hand: right-hand, register-key: register-key }
      { multiphonic-id: multiphonic-id }
    )
    
    (var-set total-fingerings fingering-id)
    (ok fingering-id)
  )
)

;; Validate multiphonic against literature database
(define-public (validate-multiphonic (multiphonic-id uint) (source (string-ascii 100)) 
                                     (composer (string-ascii 50)) (notes (string-ascii 200)))
  (let
    (
      (multiphonic (unwrap! (map-get? multiphonic-predictions { multiphonic-id: multiphonic-id }) err-not-found))
    )
    (map-set literature-database
      { multiphonic-id: multiphonic-id }
      {
        source: source,
        composer: composer,
        verified: true,
        performance-notes: notes
      }
    )
    
    (map-set multiphonic-predictions
      { multiphonic-id: multiphonic-id }
      (merge multiphonic { validated: true })
    )
    (ok true)
  )
)

;; Perform acoustic analysis
(define-public (analyze-acoustics (bore-res uint) (tone-coupling uint) 
                                  (harmonics (list 5 uint)) (centroid uint))
  (let
    (
      (analysis-id (+ (var-get calculation-counter) u1))
      (predicted-stab (/ (+ bore-res tone-coupling) u2))
    )
    (map-set acoustic-analysis
      { analysis-id: analysis-id }
      {
        bore-resonance: bore-res,
        tone-hole-coupling: tone-coupling,
        harmonic-series: harmonics,
        predicted-stability: predicted-stab,
        spectral-centroid: centroid
      }
    )
    (var-set calculation-counter analysis-id)
    (ok analysis-id)
  )
)

;; read only functions

;; Get multiphonic prediction details
(define-read-only (get-multiphonic (multiphonic-id uint))
  (map-get? multiphonic-predictions { multiphonic-id: multiphonic-id })
)

;; Get fingering combination details
(define-read-only (get-fingering (fingering-id uint))
  (map-get? fingering-combinations { fingering-id: fingering-id })
)

;; Find multiphonic by fingering
(define-read-only (find-multiphonic-by-fingering (left-hand uint) (right-hand uint) (register-key bool))
  (map-get? fingering-to-multiphonic { left-hand: left-hand, right-hand: right-hand, register-key: register-key })
)

;; Get literature validation data
(define-read-only (get-literature-data (multiphonic-id uint))
  (map-get? literature-database { multiphonic-id: multiphonic-id })
)

;; Get acoustic analysis
(define-read-only (get-analysis (analysis-id uint))
  (map-get? acoustic-analysis { analysis-id: analysis-id })
)

;; Get total counts
(define-read-only (get-total-multiphonics)
  (ok (var-get total-multiphonics))
)

(define-read-only (get-total-fingerings)
  (ok (var-get total-fingerings))
)

;; private functions

;; Calculate stability score based on pitch relationships
(define-private (calculate-stability-score (p1 uint) (p2 uint) (p3 (optional uint)))
  (let
    (
      (interval (if (> p2 p1) (- p2 p1) (- p1 p2)))
      (base-stability (if (<= interval u12) u80 u60))
    )
    (if (is-some p3)
      (/ base-stability u2)
      base-stability
    )
  )
)

;; Calculate predicted volume level
(define-private (calculate-volume-level (p1 uint) (p2 uint))
  (let
    (
      (avg-pitch (/ (+ p1 p2) u2))
    )
    (if (> avg-pitch u60) u75 u85)
  )
)

;; Calculate harmonic distance between pitches
(define-private (calculate-harmonic-distance (p1 uint) (p2 uint))
  (if (> p2 p1) (- p2 p1) (- p1 p2))
)

;; Calculate acoustic ranking for fingering
(define-private (calculate-acoustic-rank (left uint) (right uint))
  (let
    (
      (complexity (+ (count-bits left) (count-bits right)))
    )
    (if (<= complexity u8) u90 u70)
  )
)

;; Calculate ease of production
(define-private (calculate-ease-of-production (left uint) (right uint) (register bool))
  (let
    (
      (finger-count (+ (count-bits left) (count-bits right)))
      (register-penalty (if register u10 u0))
    )
    (if (<= finger-count u6) 
      (- u90 register-penalty) 
      (- u70 register-penalty)
    )
  )
)

;; Count set bits (fingers down)
(define-private (count-bits (n uint))
  (+ 
    (if (> (mod n u2) u0) u1 u0)
    (if (> (mod (/ n u2) u2) u0) u1 u0)
    (if (> (mod (/ n u4) u2) u0) u1 u0)
    (if (> (mod (/ n u8) u2) u0) u1 u0)
  )
)

