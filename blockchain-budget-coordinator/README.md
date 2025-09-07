# Web3 Game SDK for Stacks Blockchain

A comprehensive smart contract SDK built in Clarity that enables game developers to integrate Web3 functionality into their games on the Stacks blockchain. This contract provides a complete gaming infrastructure including player management, achievements, leaderboards, virtual economies, and session tracking.

## 🎮 Features

### Core Gaming Infrastructure
- **Game Registration & Management** - Register and manage games with metadata
- **Player Profiles** - Global player profiles across all games
- **Session Tracking** - Track individual gaming sessions with detailed metrics
- **Multi-Game Support** - Single contract supporting multiple games

### Achievement System
- **Achievement Creation** - Define custom achievements with rarity and rewards
- **Achievement Awards** - Award achievements to players automatically
- **Progress Tracking** - Track achievement progress with custom data
- **Reputation System** - Build player reputation through achievements

### Leaderboards & Competition
- **Multiple Leaderboard Types** - Score, time, level, and custom leaderboards
- **Seasonal Competition** - Time-bound leaderboard seasons
- **Tournament Management** - Create and manage tournaments with entry fees
- **Prize Distribution** - Automated prize pool management

### Virtual Economy
- **In-Game Items/Assets** - NFT-like functionality for game items
- **Virtual Currencies** - Game-specific currencies with STX exchange rates
- **Player Inventories** - Track item ownership and usage
- **Trading System** - Enable item and currency trading

### Administration
- **Developer Controls** - Game-specific admin functions for developers
- **Platform Administration** - Contract owner admin functions
- **Player Moderation** - Ban/verify players, deactivate games
- **Fee Management** - Configurable platform fees

## 🏗 Contract Architecture

### Data Structure Overview

```
Games
├── Game Registration & Metadata
├── Player Statistics per Game
└── Session History

Players
├── Global Player Profiles
├── Achievement Records
└── Item/Currency Ownership

Systems
├── Achievement Definitions
├── Leaderboard Management
├── Tournament Organization
└── Virtual Economy
```

### Key Data Maps

- **`games`** - Game registration and metadata
- **`player-profiles`** - Global player information
- **`game-players`** - Game-specific player statistics
- **`achievements`** - Achievement definitions
- **`player-achievements`** - Player achievement records
- **`leaderboards`** - Leaderboard configurations
- **`game-items`** - Virtual item definitions
- **`player-items`** - Player item ownership
- **`game-sessions`** - Individual gaming sessions

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for development and testing
- Stacks wallet for deployment and interaction
- Basic understanding of Clarity programming language

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd web3-game-sdk
```

2. Initialize Clarinet project:
```bash
clarinet new web3-game-sdk
cd web3-game-sdk
```

3. Add the contract to your `Clarinet.toml`:
```toml
[contracts.web3-game-sdk]
path = "contracts/web3-game-sdk.clar"
```

4. Run tests:
```bash
clarinet test
```

## 📋 Usage Examples

### For Game Developers

#### 1. Register Your Game
```clarity
;; Register a new game
(contract-call? .web3-game-sdk register-game 
  "My Awesome Game" 
  "An epic adventure game with Web3 features"
  "RPG"
  (some "https://myawesomegame.com"))
```

#### 2. Create Achievements
```clarity
;; Create an achievement for your game
(contract-call? .web3-game-sdk create-achievement
  u1  ;; game-id
  "First Victory"
  "Win your first battle"
  "common"
  "combat"
  u10   ;; reward points
  "complete_first_battle"
  (some "https://assets.game.com/achievements/first-victory.png")
  false) ;; not hidden
```

#### 3. Award Achievements
```clarity
;; Award achievement to a player
(contract-call? .web3-game-sdk award-achievement
  'SP123...PLAYER
  u1    ;; achievement-id
  (some u456)  ;; session-id
  (some "battle_id:123,enemy_type:goblin"))
```

### For Players

#### 1. Create Player Profile
```clarity
;; Create your player profile
(contract-call? .web3-game-sdk create-player-profile
  "player123"
  "Epic Gamer"
  (some "https://avatar.com/player123.png"))
```

#### 2. Join a Game
```clarity
;; Join a registered game
(contract-call? .web3-game-sdk join-game u1)
```

#### 3. Start and End Gaming Sessions
```clarity
;; Start a gaming session
(contract-call? .web3-game-sdk start-game-session u1 "ranked")

;; End the session with results
(contract-call? .web3-game-sdk end-game-session 
  u1     ;; session-id
  u1500  ;; final score
  u25    ;; experience gained
  (some "level_completed:5,items_collected:3"))
```

## 📊 Read-Only Functions

### Game Information
```clarity
;; Get game details
(contract-call? .web3-game-sdk get-game-info u1)

;; Get contract statistics
(contract-call? .web3-game-sdk get-contract-stats)
```

### Player Information
```clarity
;; Get player profile
(contract-call? .web3-game-sdk get-player-profile 'SP123...PLAYER)

;; Get player's game-specific stats
(contract-call? .web3-game-sdk get-player-game-stats u1 'SP123...PLAYER)

;; Check if player has achievement
(contract-call? .web3-game-sdk has-achievement 'SP123...PLAYER u1)
```

### Session Information
```clarity
;; Get session details
(contract-call? .web3-game-sdk get-session-info u123)
```

## 🎯 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR_NOT_AUTHORIZED | Caller not authorized for this action |
| u101 | ERR_NOT_FOUND | Requested resource not found |
| u102 | ERR_ALREADY_EXISTS | Resource already exists |
| u103 | ERR_INVALID_INPUT | Invalid input parameters |
| u104 | ERR_INSUFFICIENT_FUNDS | Insufficient funds for operation |
| u105 | ERR_GAME_NOT_ACTIVE | Game is not currently active |
| u106 | ERR_SESSION_ALREADY_ENDED | Gaming session already ended |
| u107 | ERR_INVALID_SEASON | Invalid season parameters |
| u108 | ERR_SUPPLY_EXCEEDED | Item supply limit exceeded |

## 🔒 Security Features

### Access Control
- **Developer Authorization** - Game developers can only modify their own games
- **Contract Owner Admin** - Platform-level administration functions
- **Player Verification** - Verified player system for enhanced reputation

### Anti-Abuse Measures
- **Session Validation** - Players can only end their own sessions
- **Achievement Uniqueness** - Players can only earn each achievement once
- **Ban System** - Ability to ban players from specific games

### Input Validation
- **String Length Limits** - Prevents excessive data storage costs
- **Numerical Bounds** - Validates numerical inputs within reasonable ranges
- **Existence Checks** - Verifies related entities exist before operations

## 🎨 Customization

### Game Categories
Common categories include: `RPG`, `Strategy`, `Action`, `Puzzle`, `Sports`, `Racing`, `Simulation`

### Achievement Rarities
Standard rarities: `common`, `uncommon`, `rare`, `epic`, `legendary`

### Session Types
Session types: `casual`, `ranked`, `tournament`, `practice`

### Item Types
Item categories: `weapon`, `armor`, `consumable`, `cosmetic`, `tool`, `material`

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/new-feature`
3. Write tests for your changes
4. Ensure all tests pass: `clarinet test`
5. Submit a pull request with detailed description

### Development Guidelines
- Follow Clarity best practices
- Add comprehensive test coverage
- Update documentation for new features
- Maintain backwards compatibility

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

- **Documentation**: [Stacks Documentation](https://docs.stacks.co)
- **Clarity Reference**: [Clarity Language Reference](https://docs.stacks.co/clarity/)
- **Community**: [Stacks Discord](https://discord.gg/stacks)

## 🔮 Roadmap

### Upcoming Features
- [ ] NFT marketplace integration
- [ ] Cross-game item trading
- [ ] DAO governance for platform decisions
- [ ] Mobile SDK wrapper
- [ ] Unity/Unreal Engine plugins
- [ ] Real-time leaderboard updates
- [ ] Social features (friends, guilds)
- [ ] In-game advertising system

### Version History
- **v1.0.0** - Initial release with core gaming features
- **v1.1.0** - Enhanced achievement system and leaderboards
- **v1.2.0** - Virtual economy and item management
- **v2.0.0** - Tournament system and prize distribution

---

**Built with ❤️ for the Stacks ecosystem** ---------