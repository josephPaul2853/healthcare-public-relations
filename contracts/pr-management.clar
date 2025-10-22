;; Healthcare Public Relations Communication Platform

(define-map pr-campaigns
  { campaign-id: uint }
  {
    agency: principal,
    client-name: (string-ascii 100),
    campaign-type: (string-ascii 50),
    start-date: uint,
    status: (string-ascii 20),
    is-active: bool
  }
)

(define-map crisis-events
  { event-id: uint }
  {
    campaign-id: uint,
    event-description: (string-ascii 300),
    severity-level: uint,
    response-plan: (string-ascii 200),
    reported-date: uint,
    resolution-status: (string-ascii 20),
    resolved: bool
  }
)

(define-map media-relations
  { relation-id: uint }
  {
    campaign-id: uint,
    media-outlet: (string-ascii 100),
    contact-type: (string-ascii 50),
    interaction-date: uint,
    outcome: (string-ascii 100)
  }
)

(define-map reputation-monitoring
  { monitor-id: uint }
  {
    campaign-id: uint,
    sentiment-score: uint,
    monitoring-date: uint,
    key-metrics: (string-ascii 200),
    alert-triggered: bool
  }
)

(define-map stakeholder-engagement
  { engagement-id: uint }
  {
    campaign-id: uint,
    stakeholder-group: (string-ascii 100),
    engagement-type: (string-ascii 50),
    interaction-date: uint,
    feedback: (string-ascii 200)
  }
)

(define-data-var campaign-counter uint u0)
(define-data-var event-counter uint u0)
(define-data-var relation-counter uint u0)
(define-data-var monitor-counter uint u0)
(define-data-var engagement-counter uint u0)

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-data (err u102))

(define-public (create-campaign
  (client-name (string-ascii 100))
  (campaign-type (string-ascii 50))
  (start-date uint))
  (let
    (
      (new-id (+ (var-get campaign-counter) u1))
    )
    (map-set pr-campaigns
      { campaign-id: new-id }
      {
        agency: tx-sender,
        client-name: client-name,
        campaign-type: campaign-type,
        start-date: start-date,
        status: "active",
        is-active: true
      }
    )
    (var-set campaign-counter new-id)
    (ok new-id)
  )
)

(define-public (report-crisis
  (campaign-id uint)
  (event-description (string-ascii 300))
  (severity-level uint)
  (response-plan (string-ascii 200))
  (reported-date uint))
  (let
    (
      (campaign (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) err-not-found))
      (new-event-id (+ (var-get event-counter) u1))
    )
    (asserts! (is-eq (get agency campaign) tx-sender) err-unauthorized)
    (asserts! (get is-active campaign) err-unauthorized)
    (map-set crisis-events
      { event-id: new-event-id }
      {
        campaign-id: campaign-id,
        event-description: event-description,
        severity-level: severity-level,
        response-plan: response-plan,
        reported-date: reported-date,
        resolution-status: "in-progress",
        resolved: false
      }
    )
    (var-set event-counter new-event-id)
    (ok new-event-id)
  )
)

(define-public (resolve-crisis
  (event-id uint))
  (let
    (
      (event (unwrap! (map-get? crisis-events { event-id: event-id }) err-not-found))
      (campaign (unwrap! (map-get? pr-campaigns { campaign-id: (get campaign-id event) }) err-not-found))
    )
    (asserts! (is-eq (get agency campaign) tx-sender) err-unauthorized)
    (map-set crisis-events
      { event-id: event-id }
      (merge event { resolved: true, resolution-status: "resolved" })
    )
    (ok true)
  )
)

(define-public (log-media-interaction
  (campaign-id uint)
  (media-outlet (string-ascii 100))
  (contact-type (string-ascii 50))
  (interaction-date uint)
  (outcome (string-ascii 100)))
  (let
    (
      (campaign (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) err-not-found))
      (new-relation-id (+ (var-get relation-counter) u1))
    )
    (asserts! (is-eq (get agency campaign) tx-sender) err-unauthorized)
    (map-set media-relations
      { relation-id: new-relation-id }
      {
        campaign-id: campaign-id,
        media-outlet: media-outlet,
        contact-type: contact-type,
        interaction-date: interaction-date,
        outcome: outcome
      }
    )
    (var-set relation-counter new-relation-id)
    (ok new-relation-id)
  )
)

(define-public (record-reputation-metrics
  (campaign-id uint)
  (sentiment-score uint)
  (monitoring-date uint)
  (key-metrics (string-ascii 200))
  (alert-triggered bool))
  (let
    (
      (campaign (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) err-not-found))
      (new-monitor-id (+ (var-get monitor-counter) u1))
    )
    (asserts! (is-eq (get agency campaign) tx-sender) err-unauthorized)
    (map-set reputation-monitoring
      { monitor-id: new-monitor-id }
      {
        campaign-id: campaign-id,
        sentiment-score: sentiment-score,
        monitoring-date: monitoring-date,
        key-metrics: key-metrics,
        alert-triggered: alert-triggered
      }
    )
    (var-set monitor-counter new-monitor-id)
    (ok new-monitor-id)
  )
)

(define-public (log-stakeholder-engagement
  (campaign-id uint)
  (stakeholder-group (string-ascii 100))
  (engagement-type (string-ascii 50))
  (interaction-date uint)
  (feedback (string-ascii 200)))
  (let
    (
      (campaign (unwrap! (map-get? pr-campaigns { campaign-id: campaign-id }) err-not-found))
      (new-engagement-id (+ (var-get engagement-counter) u1))
    )
    (asserts! (is-eq (get agency campaign) tx-sender) err-unauthorized)
    (map-set stakeholder-engagement
      { engagement-id: new-engagement-id }
      {
        campaign-id: campaign-id,
        stakeholder-group: stakeholder-group,
        engagement-type: engagement-type,
        interaction-date: interaction-date,
        feedback: feedback
      }
    )
    (var-set engagement-counter new-engagement-id)
    (ok new-engagement-id)
  )
)

(define-read-only (get-campaign (campaign-id uint))
  (map-get? pr-campaigns { campaign-id: campaign-id })
)

(define-read-only (get-crisis-event (event-id uint))
  (map-get? crisis-events { event-id: event-id })
)

(define-read-only (get-media-relation (relation-id uint))
  (map-get? media-relations { relation-id: relation-id })
)

(define-read-only (get-reputation-data (monitor-id uint))
  (map-get? reputation-monitoring { monitor-id: monitor-id })
)

(define-read-only (get-stakeholder-data (engagement-id uint))
  (map-get? stakeholder-engagement { engagement-id: engagement-id })
)


;; title: pr-management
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

