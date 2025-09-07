;; Web3 Game SDK Contract for Stacks Blockchain
;; A comprehensive SDK for integrating Web3 functionality into games
;; Written in Clarity for Clarinet development environment

;; ===========================================
;; CONSTANTS AND ERROR CODES
;; ===========================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_INPUT (err u103))
(define-constant ERR_INSUFFICIENT_FUNDS (err u104))
(define-constant ERR_GAME_NOT_ACTIVE (err u105))
(define-constant ERR_SESSION_ALREADY_ENDED (err u106))
(define-constant ERR_INVALID_SEASON (err u107))
(define-constant ERR_SUPPLY_EXCEEDED (err u108))

;; ===========================================
;; DATA VARIABLES
;; ===========================================

(define-data-var next-game-id uint u1)
(define-data-var next-achievement-id uint u1)
(define-data-var next-item-id uint u1)
(define-data-var next-session-id uint u1)
(define-data-var next-leaderboard-id uint u1)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; ===========================================
;; DATA MAPS
;; ===========================================

;; Game registration and metadata
(define-map games
  { game-id: uint }
  {
    name: (string-ascii 64),
    developer: principal,
    description: (string-ascii 256),
    category: (string-ascii 32),
    is-active: bool,
    created-at: uint,
    total-players: uint,
    total-sessions: uint,
    website-url: (optional (string-ascii 128))
  }
)

;; Player profiles (global across all games)
(define-map player-profiles
  { player: principal }
  {
    username: (string-ascii 32),
    display-name: (string-ascii 64),
    avatar-url: (optional (string-ascii 128)),
    total-games-played: uint,
    total-achievements: uint,
    total-playtime: uint,
    reputation-score: uint,
    created-at: uint,
    is-verified: bool,
    is-active: bool
  }
)

;; Game-specific player statistics
(define-map game-players
  { game-id: uint, player: principal }
  {
    level: uint,
    experience: uint,
    total-score: uint,
    high-score: uint,
    playtime-minutes: uint,
    sessions-played: uint,
    first-played: uint,
    last-played: uint,
    is-banned: bool,
    player-rank: (optional uint)
  }
)

;; Achievement definitions
(define-map achievements
  { achievement-id: uint }
  {
    game-id: uint,
    name: (string-ascii 64),
    description: (string-ascii 256),
    rarity: (string-ascii 16), ;; common, uncommon, rare, epic, legendary
    category: (string-ascii 32),
    reward-points: uint,
    reward-currency: (optional uint),
    unlock-condition: (string-ascii 128),
    icon-url: (optional (string-ascii 128)),
    is-hidden: bool,
    is-active: bool,
    created-by: principal,
    created-at: uint
  }
)

;; Player achievement records
(define-map player-achievements
  { player: principal, achievement-id: uint }
  {
    earned-at: uint,
    game-session-id: (optional uint),
    progress-data: (optional (string-ascii 256))
  }
)

;; Leaderboard definitions
(define-map leaderboards
  { leaderboard-id: uint }
  {
    game-id: uint,
    name: (string-ascii 64),
    description: (string-ascii 256),
    leaderboard-type: (string-ascii 16), ;; score, time, level, custom
    season-number: uint,
    start-block: uint,
    end-block: uint,
    max-entries: uint,
    prize-pool-stx: uint,
    is-active: bool,
    created-by: principal
  }
)

;; Leaderboard entries
(define-map leaderboard-entries
  { leaderboard-id: uint, player: principal }
  {
    score: uint,
    rank: uint,
    additional-data: (optional (string-ascii 128)),
    submitted-at: uint,
    is-verified: bool
  }
)

;; In-game items/assets (NFT-like functionality)
(define-map game-items
  { item-id: uint }
  {
    game-id: uint,
    name: (string-ascii 64),
    description: (string-ascii 256),
    item-type: (string-ascii 32), ;; weapon, armor, consumable, cosmetic, etc.
    rarity: (string-ascii 16),
    attributes: (string-ascii 512), ;; JSON-like string for item attributes
    metadata-uri: (optional (string-ascii 256)),
    max-supply: uint,
    current-supply: uint,
    mintable: bool,
    tradeable: bool,
    created-by: principal,
    created-at: uint
  }
)

;; Player item ownership
(define-map player-items
  { player: principal, item-id: uint }
  {
    quantity: uint,
    acquired-at: uint,
    last-used: (optional uint),
    is-equipped: bool,
    custom-data: (optional (string-ascii 256))
  }
)

;; Virtual currency definitions
(define-map game-currencies
  { game-id: uint, currency-symbol: (string-ascii 8) }
  {
    name: (string-ascii 32),
    total-supply: uint,
    circulating-supply: uint,
    decimals: uint,
    exchange-rate-ustx: uint, ;; Rate to micro-STX
    is-mintable: bool,
    is-tradeable: bool,
    is-active: bool
  }
)

;; Player currency balances
(define-map player-balances
  { player: principal, game-id: uint, currency-symbol: (string-ascii 8) }
  { balance: uint, last-updated: uint }
)

;; Gaming session tracking
(define-map game-sessions
  { session-id: uint }
  {
    player: principal,
    game-id: uint,
    session-type: (string-ascii 16), ;; casual, ranked, tournament
    start-block: uint,
    end-block: (optional uint),
    duration-minutes: (optional uint),
    score-achieved: uint,
    experience-gained: uint,
    currency-earned: uint,
    achievements-unlocked: uint,
    session-data: (optional (string-ascii 512))
  }
)

;; Tournament management
(define-map tournaments
  { tournament-id: uint }
  {
    game-id: uint,
    name: (string-ascii 64),
    entry-fee-stx: uint,
    max-participants: uint,
    current-participants: uint,
    prize-distribution: (string-ascii 128), ;; JSON format for prize structure
    start-block: uint,
    end-block: uint,
    tournament-status: (string-ascii 16), ;; upcoming, active, completed, cancelled
    created-by: principal
  }
)

;; ===========================================
;; GAME MANAGEMENT FUNCTIONS
;; ===========================================

;; Register a new game
(define-public (register-game 
    (name (string-ascii 64))
    (description (string-ascii 256))
    (category (string-ascii 32))
    (website-url (optional (string-ascii 128))))
  (let ((game-id (var-get next-game-id)))
    (asserts! (and (> (len name) u0) (<= (len name) u64)) ERR_INVALID_INPUT)
    (asserts! (and (> (len description) u0) (<= (len description) u256)) ERR_INVALID_INPUT)
    (asserts! (and (> (len category) u0) (<= (len category) u32)) ERR_INVALID_INPUT)
    
    (map-set games
      { game-id: game-id }
      {
        name: name,
        developer: tx-sender,
        description: description,
        category: category,
        is-active: true,
        created-at: stacks-block-height,
        total-players: u0,
        total-sessions: u0,
        website-url: website-url
      }
    )
    (var-set next-game-id (+ game-id u1))
    (ok game-id)
  )
)

;; Update game information (developer only)
(define-public (update-game-info 
    (game-id uint)
    (description (string-ascii 256))
    (website-url (optional (string-ascii 128))))
  (let ((game (unwrap! (map-get? games { game-id: game-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq (get developer game) tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (and (> (len description) u0) (<= (len description) u256)) ERR_INVALID_INPUT)
    
    (map-set games
      { game-id: game-id }
      (merge game {
        description: description,
        website-url: website-url
      })
    )
    (ok true)
  )
)

;; ===========================================
;; PLAYER MANAGEMENT FUNCTIONS
;; ===========================================

;; Create player profile
(define-public (create-player-profile 
    (username (string-ascii 32))
    (display-name (string-ascii 64))
    (avatar-url (optional (string-ascii 128))))
  (let ((existing-profile (map-get? player-profiles { player: tx-sender })))
    (asserts! (is-none existing-profile) ERR_ALREADY_EXISTS)
    (asserts! (and (> (len username) u2) (<= (len username) u32)) ERR_INVALID_INPUT)
    (asserts! (and (> (len display-name) u0) (<= (len display-name) u64)) ERR_INVALID_INPUT)
    
    (map-set player-profiles
      { player: tx-sender }
      {
        username: username,
        display-name: display-name,
        avatar-url: avatar-url,
        total-games-played: u0,
        total-achievements: u0,
        total-playtime: u0,
        reputation-score: u100, ;; Starting reputation
        created-at: stacks-block-height,
        is-verified: false,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Update player profile
(define-public (update-player-profile 
    (display-name (string-ascii 64))
    (avatar-url (optional (string-ascii 128))))
  (let ((profile (unwrap! (map-get? player-profiles { player: tx-sender }) ERR_NOT_FOUND)))
    (asserts! (and (> (len display-name) u0) (<= (len display-name) u64)) ERR_INVALID_INPUT)
    
    (map-set player-profiles
      { player: tx-sender }
      (merge profile {
        display-name: display-name,
        avatar-url: avatar-url
      })
    )
    (ok true)
  )
)

;; Join a game
(define-public (join-game (game-id uint))
  (let ((game (unwrap! (map-get? games { game-id: game-id }) ERR_NOT_FOUND))
        (player-game-data (map-get? game-players { game-id: game-id, player: tx-sender })))
    (asserts! (get is-active game) ERR_GAME_NOT_ACTIVE)
    (asserts! (is-none player-game-data) ERR_ALREADY_EXISTS)
    
    ;; Create player-game relationship
    (map-set game-players
      { game-id: game-id, player: tx-sender }
      {
        level: u1,
        experience: u0,
        total-score: u0,
        high-score: u0,
        playtime-minutes: u0,
        sessions-played: u0,
        first-played: stacks-block-height,
        last-played: stacks-block-height,
        is-banned: false,
        player-rank: none
      }
    )
    
    ;; Update game statistics
    (map-set games
      { game-id: game-id }
      (merge game { total-players: (+ (get total-players game) u1) })
    )
    
    ;; Update player profile
    (let ((profile (unwrap! (map-get? player-profiles { player: tx-sender }) ERR_NOT_FOUND)))
      (map-set player-profiles
        { player: tx-sender }
        (merge profile { total-games-played: (+ (get total-games-played profile) u1) })
      )
    )
    
    (ok true)
  )
)

;; ===========================================
;; SESSION MANAGEMENT FUNCTIONS
;; ===========================================

;; Start a gaming session
(define-public (start-game-session 
    (game-id uint)
    (session-type (string-ascii 16)))
  (let ((session-id (var-get next-session-id))
        (player-data (unwrap! (map-get? game-players { game-id: game-id, player: tx-sender }) ERR_NOT_FOUND)))
    (asserts! (not (get is-banned player-data)) ERR_NOT_AUTHORIZED)
    
    (map-set game-sessions
      { session-id: session-id }
      {
        player: tx-sender,
        game-id: game-id,
        session-type: session-type,
        start-block: stacks-block-height,
        end-block: none,
        duration-minutes: none,
        score-achieved: u0,
        experience-gained: u0,
        currency-earned: u0,
        achievements-unlocked: u0,
        session-data: none
      }
    )
    (var-set next-session-id (+ session-id u1))
    (ok session-id)
  )
)

;; End a gaming session
(define-public (end-game-session 
    (session-id uint)
    (final-score uint)
    (experience-gained uint)
    (session-data (optional (string-ascii 512))))
  (let ((session (unwrap! (map-get? game-sessions { session-id: session-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq (get player session) tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (is-none (get end-block session)) ERR_SESSION_ALREADY_ENDED)
    
    (let ((game-id (get game-id session))
          (duration (- stacks-block-height (get start-block session))))
      
      ;; Update session record
      (map-set game-sessions
        { session-id: session-id }
        (merge session {
          end-block: (some stacks-block-height),
          duration-minutes: (some (/ duration u10)), ;; Approximate minutes
          score-achieved: final-score,
          experience-gained: experience-gained,
          session-data: session-data
        })
      )
      
      ;; Update player-game statistics
      (let ((player-data (unwrap! (map-get? game-players { game-id: game-id, player: tx-sender }) ERR_NOT_FOUND)))
        (map-set game-players
          { game-id: game-id, player: tx-sender }
          (merge player-data {
            total-score: (+ (get total-score player-data) final-score),
            high-score: (if (> final-score (get high-score player-data)) 
                           final-score 
                           (get high-score player-data)),
            experience: (+ (get experience player-data) experience-gained),
            playtime-minutes: (+ (get playtime-minutes player-data) (/ duration u10)),
            sessions-played: (+ (get sessions-played player-data) u1),
            last-played: stacks-block-height
          })
        )
      )
      
      ;; Update game statistics
      (let ((game (unwrap! (map-get? games { game-id: game-id }) ERR_NOT_FOUND)))
        (map-set games
          { game-id: game-id }
          (merge game { total-sessions: (+ (get total-sessions game) u1) })
        )
      )
    )
    (ok true)
  )
)

;; ===========================================
;; ACHIEVEMENT SYSTEM FUNCTIONS
;; ===========================================

;; Create achievement (game developer only)
(define-public (create-achievement 
    (game-id uint)
    (name (string-ascii 64))
    (description (string-ascii 256))
    (rarity (string-ascii 16))
    (category (string-ascii 32))
    (reward-points uint)
    (unlock-condition (string-ascii 128))
    (icon-url (optional (string-ascii 128)))
    (is-hidden bool))
  (let ((achievement-id (var-get next-achievement-id))
        (game (unwrap! (map-get? games { game-id: game-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq (get developer game) tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (and (> (len name) u0) (<= (len name) u64)) ERR_INVALID_INPUT)
    (asserts! (and (> (len description) u0) (<= (len description) u256)) ERR_INVALID_INPUT)
    
    (map-set achievements
      { achievement-id: achievement-id }
      {
        game-id: game-id,
        name: name,
        description: description,
        rarity: rarity,
        category: category,
        reward-points: reward-points,
        reward-currency: none,
        unlock-condition: unlock-condition,
        icon-url: icon-url,
        is-hidden: is-hidden,
        is-active: true,
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    (var-set next-achievement-id (+ achievement-id u1))
    (ok achievement-id)
  )
)

;; Award achievement to player (game developer only)
(define-public (award-achievement 
    (player principal)
    (achievement-id uint)
    (session-id (optional uint))
    (progress-data (optional (string-ascii 256))))
  (let ((achievement (unwrap! (map-get? achievements { achievement-id: achievement-id }) ERR_NOT_FOUND))
        (game (unwrap! (map-get? games { game-id: (get game-id achievement) }) ERR_NOT_FOUND))
        (existing-award (map-get? player-achievements { player: player, achievement-id: achievement-id })))
    (asserts! (is-eq (get developer game) tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (is-none existing-award) ERR_ALREADY_EXISTS)
    (asserts! (get is-active achievement) ERR_INVALID_INPUT)
    
    ;; Record achievement
    (map-set player-achievements
      { player: player, achievement-id: achievement-id }
      {
        earned-at: stacks-block-height,
        game-session-id: session-id,
        progress-data: progress-data
      }
    )
    
    ;; Update player profile
    (let ((profile (unwrap! (map-get? player-profiles { player: player }) ERR_NOT_FOUND)))
      (map-set player-profiles
        { player: player }
        (merge profile { 
          total-achievements: (+ (get total-achievements profile) u1),
          reputation-score: (+ (get reputation-score profile) (get reward-points achievement))
        })
      )
    )
    
    (ok true)
  )
)

;; ===========================================
;; READ-ONLY FUNCTIONS
;; ===========================================

;; Get game information
(define-read-only (get-game-info (game-id uint))
  (map-get? games { game-id: game-id })
)

;; Get player profile
(define-read-only (get-player-profile (player principal))
  (map-get? player-profiles { player: player })
)

;; Get player game statistics
(define-read-only (get-player-game-stats (game-id uint) (player principal))
  (map-get? game-players { game-id: game-id, player: player })
)

;; Get achievement information
(define-read-only (get-achievement-info (achievement-id uint))
  (map-get? achievements { achievement-id: achievement-id })
)

;; Check if player has specific achievement
(define-read-only (has-achievement (player principal) (achievement-id uint))
  (is-some (map-get? player-achievements { player: player, achievement-id: achievement-id }))
)

;; Get session information
(define-read-only (get-session-info (session-id uint))
  (map-get? game-sessions { session-id: session-id })
)

;; Get current counter values
(define-read-only (get-contract-stats)
  {
    total-games: (- (var-get next-game-id) u1),
    total-achievements: (- (var-get next-achievement-id) u1),
    total-items: (- (var-get next-item-id) u1),
    total-sessions: (- (var-get next-session-id) u1),
    platform-fee: (var-get platform-fee-percentage)
  }
)

;; ===========================================
;; ADMIN FUNCTIONS (CONTRACT OWNER ONLY)
;; ===========================================

;; Set platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (<= new-fee u10) ERR_INVALID_INPUT) ;; Max 10%
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

;; Verify player
(define-public (verify-player (player principal))
  (let ((profile (unwrap! (map-get? player-profiles { player: player }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set player-profiles
      { player: player }
      (merge profile { is-verified: true })
    )
    (ok true)
  )
)

;; Deactivate game
(define-public (deactivate-game (game-id uint))
  (let ((game (unwrap! (map-get? games { game-id: game-id }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set games
      { game-id: game-id }
      (merge game { is-active: false })
    )
    (ok true)
  )
)

;; Ban player from game
(define-public (ban-player-from-game (game-id uint) (player principal))
  (let ((player-data (unwrap! (map-get? game-players { game-id: game-id, player: player }) ERR_NOT_FOUND)))
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set game-players
      { game-id: game-id, player: player }
      (merge player-data { is-banned: true })
    )
    (ok true)
  )
)