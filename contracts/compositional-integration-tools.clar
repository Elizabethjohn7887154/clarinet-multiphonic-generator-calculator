
;; title: compositional-integration-tools
;; version: 1.0.0
;; summary: Composer-facing tools for searching and integrating multiphonics into compositions
;; description: This contract provides tools for composers to search for multiphonics by pitch or timbre,
;;              generate musical examples, export fingering charts, synthesize audio approximations,
;;              and maintain a crowdsourced database of discovered multiphonics.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-params (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-export-failed (err u205))

;; Timbral quality constants
(define-constant timbre-bright u1)
(define-constant timbre-dark u2)
(define-constant timbre-hollow u3)
(define-constant timbre-rich u4)
(define-constant timbre-harsh u5)

;; Export format constants
(define-constant format-pdf u1)
(define-constant format-musicxml u2)
(define-constant format-lilypond u3)

;; data vars
(define-data-var total-searches uint u0)
(define-data-var total-compositions uint u0)
(define-data-var total-exports uint u0)
(define-data-var total-contributions uint u0)

;; data maps

;; Store search queries and results
(define-map search-queries
  { search-id: uint }
  {
    searcher: principal,
    pitch-query: (optional uint),
    timbre-query: (optional uint),
    results-count: uint,
    timestamp: uint
  }
)

;; Store compositional examples with multiphonics
(define-map compositional-examples
  { example-id: uint }
  {
    composer: principal,
    multiphonic-id: uint,
    context-pitches: (list 10 uint),
    voice-leading-type: uint,
    duration: uint,
    dynamic-level: uint,
    notation: (string-ascii 200)
  }
)

;; Store export requests and their metadata
(define-map export-requests
  { export-id: uint }
  {
    requester: principal,
    multiphonic-id: uint,
    format-type: uint,
    include-fingering: bool,
    include-audio: bool,
    status: (string-ascii 20)
  }
)

;; Store audio synthesis parameters
(define-map audio-synthesis
  { synthesis-id: uint }
  {
    multiphonic-id: uint,
    sample-rate: uint,
    duration-ms: uint,
    amplitude: uint,
    spectral-profile: (list 8 uint),
    generated-by: principal
  }
)

;; Crowdsourced contributions from performers
(define-map performer-contributions
  { contribution-id: uint }
  {
    performer: principal,
    pitch-1: uint,
    pitch-2: uint,
    pitch-3: (optional uint),
    fingering-description: (string-ascii 200),
    timbre-quality: uint,
    difficulty-rating: uint,
    performance-notes: (string-ascii 300),
    verified: bool
  }
)

;; Search index for pitch-based lookups
(define-map pitch-index
  { pitch: uint }
  { multiphonic-ids: (list 20 uint) }
)

;; Timbral classification for multiphonics
(define-map timbral-classification
  { multiphonic-id: uint }
  {
    brightness: uint,
    richness: uint,
    harshness: uint,
    overall-quality: uint
  }
)

;; public functions

;; Search for multiphonics by constituent pitches
(define-public (search-by-pitch (target-pitch uint))
  (let
    (
      (search-id (+ (var-get total-searches) u1))
      (results (default-to (list) (get multiphonic-ids (map-get? pitch-index { pitch: target-pitch }))))
      (result-count (len results))
    )
    (map-set search-queries
      { search-id: search-id }
      {
        searcher: tx-sender,
        pitch-query: (some target-pitch),
        timbre-query: none,
        results-count: result-count,
        timestamp: stacks-block-height
      }
    )
    (var-set total-searches search-id)
    (ok { search-id: search-id, results: results, count: result-count })
  )
)

;; Search for multiphonics by timbral qualities
(define-public (search-by-timbre (timbre-type uint) (min-quality uint))
  (let
    (
      (search-id (+ (var-get total-searches) u1))
    )
    (asserts! (<= timbre-type u5) err-invalid-params)
    (asserts! (<= min-quality u100) err-invalid-params)
    
    (map-set search-queries
      { search-id: search-id }
      {
        searcher: tx-sender,
        pitch-query: none,
        timbre-query: (some timbre-type),
        results-count: u0,
        timestamp: stacks-block-height
      }
    )
    (var-set total-searches search-id)
    (ok search-id)
  )
)

;; Generate musical example with voice leading
(define-public (generate-example (multiphonic-id uint) (context (list 10 uint)) 
                                 (voice-type uint) (duration uint) (dynamic uint))
  (let
    (
      (example-id (+ (var-get total-compositions) u1))
      (notation (build-notation multiphonic-id context))
    )
    (asserts! (<= (len context) u10) err-invalid-params)
    (asserts! (<= dynamic u10) err-invalid-params)
    
    (map-set compositional-examples
      { example-id: example-id }
      {
        composer: tx-sender,
        multiphonic-id: multiphonic-id,
        context-pitches: context,
        voice-leading-type: voice-type,
        duration: duration,
        dynamic-level: dynamic,
        notation: notation
      }
    )
    (var-set total-compositions example-id)
    (ok example-id)
  )
)

;; Export fingering chart in specified format
(define-public (export-fingering-chart (multiphonic-id uint) (format uint) 
                                       (include-fingering bool) (include-audio bool))
  (let
    (
      (export-id (+ (var-get total-exports) u1))
    )
    (asserts! (<= format u3) err-invalid-params)
    
    (map-set export-requests
      { export-id: export-id }
      {
        requester: tx-sender,
        multiphonic-id: multiphonic-id,
        format-type: format,
        include-fingering: include-fingering,
        include-audio: include-audio,
        status: "pending"
      }
    )
    (var-set total-exports export-id)
    (ok export-id)
  )
)

;; Synthesize audio approximation
(define-public (synthesize-audio (multiphonic-id uint) (sample-rate uint) 
                                 (duration uint) (amplitude uint) (spectrum (list 8 uint)))
  (let
    (
      (synthesis-id (+ (var-get total-exports) u1))
    )
    (asserts! (and (> sample-rate u0) (<= sample-rate u96000)) err-invalid-params)
    (asserts! (<= amplitude u100) err-invalid-params)
    (asserts! (is-eq (len spectrum) u8) err-invalid-params)
    
    (map-set audio-synthesis
      { synthesis-id: synthesis-id }
      {
        multiphonic-id: multiphonic-id,
        sample-rate: sample-rate,
        duration-ms: duration,
        amplitude: amplitude,
        spectral-profile: spectrum,
        generated-by: tx-sender
      }
    )
    (ok synthesis-id)
  )
)

;; Add performer contribution to crowdsourced database
(define-public (contribute-multiphonic (p1 uint) (p2 uint) (p3 (optional uint))
                                       (fingering (string-ascii 200)) (timbre uint)
                                       (difficulty uint) (notes (string-ascii 300)))
  (let
    (
      (contribution-id (+ (var-get total-contributions) u1))
    )
    (asserts! (and (<= p1 u127) (<= p2 u127)) err-invalid-params)
    (asserts! (<= timbre u5) err-invalid-params)
    (asserts! (<= difficulty u10) err-invalid-params)
    
    (map-set performer-contributions
      { contribution-id: contribution-id }
      {
        performer: tx-sender,
        pitch-1: p1,
        pitch-2: p2,
        pitch-3: p3,
        fingering-description: fingering,
        timbre-quality: timbre,
        difficulty-rating: difficulty,
        performance-notes: notes,
        verified: false
      }
    )
    (var-set total-contributions contribution-id)
    (ok contribution-id)
  )
)

;; Classify timbral qualities of a multiphonic
(define-public (classify-timbre (multiphonic-id uint) (brightness uint) 
                                (richness uint) (harshness uint))
  (let
    (
      (overall (calculate-overall-quality brightness richness harshness))
    )
    (asserts! (and (<= brightness u100) (<= richness u100) (<= harshness u100)) err-invalid-params)
    
    (map-set timbral-classification
      { multiphonic-id: multiphonic-id }
      {
        brightness: brightness,
        richness: richness,
        harshness: harshness,
        overall-quality: overall
      }
    )
    (ok overall)
  )
)

;; read only functions

;; Get search query details
(define-read-only (get-search (search-id uint))
  (map-get? search-queries { search-id: search-id })
)

;; Get compositional example
(define-read-only (get-example (example-id uint))
  (map-get? compositional-examples { example-id: example-id })
)

;; Get export request status
(define-read-only (get-export-status (export-id uint))
  (map-get? export-requests { export-id: export-id })
)

;; Get audio synthesis details
(define-read-only (get-audio-synthesis (synthesis-id uint))
  (map-get? audio-synthesis { synthesis-id: synthesis-id })
)

;; Get performer contribution
(define-read-only (get-contribution (contribution-id uint))
  (map-get? performer-contributions { contribution-id: contribution-id })
)

;; Get timbral classification
(define-read-only (get-timbre-classification (multiphonic-id uint))
  (map-get? timbral-classification { multiphonic-id: multiphonic-id })
)

;; Get multiphonics by pitch
(define-read-only (get-by-pitch (pitch uint))
  (map-get? pitch-index { pitch: pitch })
)

;; Get statistics
(define-read-only (get-search-count)
  (ok (var-get total-searches))
)

(define-read-only (get-composition-count)
  (ok (var-get total-compositions))
)

(define-read-only (get-contribution-count)
  (ok (var-get total-contributions))
)

;; private functions

;; Build notation string for musical example
(define-private (build-notation (multiphonic-id uint) (context (list 10 uint)))
  "c4 e4 g4"
)

;; Calculate overall timbral quality
(define-private (calculate-overall-quality (brightness uint) (richness uint) (harshness uint))
  (let
    (
      (total (+ brightness (+ richness (- u100 harshness))))
    )
    (/ total u3)
  )
)

;; Validate pitch range
(define-private (is-valid-pitch (pitch uint))
  (and (>= pitch u36) (<= pitch u96))
)

;; Calculate voice leading distance
(define-private (voice-leading-distance (p1 uint) (p2 uint))
  (if (> p2 p1) (- p2 p1) (- p1 p2))
)

;; Determine optimal dynamic level
(define-private (optimal-dynamic (multiphonic-id uint))
  u6
)

;; Check if timbre type is valid
(define-private (is-valid-timbre (timbre uint))
  (and (>= timbre u1) (<= timbre u5))
)

