import { describe, expect, it } from "vitest";

const accounts = simnet.getAccounts();
const deployer = accounts.get("deployer")!;
const wallet1 = accounts.get("wallet_1")!;
const wallet2 = accounts.get("wallet_2")!;
const wallet3 = accounts.get("wallet_3")!;

const contractName = "web3-game-sdk";

describe("Web3 Game SDK Contract Tests", () => {
  describe("Game Registration", () => {
    it("should allow developers to register a new game", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Epic Adventure"),
          stringAscii("An amazing blockchain RPG game"),
          stringAscii("RPG"),
          some(stringAscii("https://epicadventure.com"))
        ],
        deployer
      );

      expect(result).toBeOk(uint(1));
    });

    it("should increment game ID for each new game", () => {
      // Register first game
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Game One"),
          stringAscii("First game"),
          stringAscii("Action"),
          none()
        ],
        deployer
      );

      // Register second game
      const { result } = simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Game Two"),
          stringAscii("Second game"),
          stringAscii("Strategy"),
          none()
        ],
        wallet1
      );

      expect(result).toBeOk(uint(2));
    });

    it("should reject games with empty names", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii(""),
          stringAscii("Game with empty name"),
          stringAscii("Action"),
          none()
        ],
        deployer
      );

      expect(result).toBeErr(uint(103)); // ERR_INVALID_INPUT
    });

    it("should reject games with empty descriptions", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Valid Game"),
          stringAscii(""),
          stringAscii("Action"),
          none()
        ],
        deployer
      );

      expect(result).toBeErr(uint(103)); // ERR_INVALID_INPUT
    });
  });

  describe("Player Profile Management", () => {
    it("should allow users to create player profiles", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("player123"),
          stringAscii("Epic Gamer"),
          some(stringAscii("https://avatar.com/pic.jpg"))
        ],
        wallet1
      );

      expect(result).toBeOk(bool(true));
    });

    it("should prevent duplicate profile creation", () => {
      // Create first profile
      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("player1"),
          stringAscii("Gamer One"),
          none()
        ],
        wallet1
      );

      // Try to create duplicate profile
      const { result } = simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("player1_new"),
          stringAscii("Gamer One New"),
          none()
        ],
        wallet1
      );

      expect(result).toBeErr(uint(102)); // ERR_ALREADY_EXISTS
    });

    it("should reject usernames that are too short", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("ab"), // Only 2 characters
          stringAscii("Short Name User"),
          none()
        ],
        wallet2
      );

      expect(result).toBeErr(uint(103)); // ERR_INVALID_INPUT
    });

    it("should allow profile updates", () => {
      // Create profile first
      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("updatetest"),
          stringAscii("Original Name"),
          none()
        ],
        wallet2
      );

      // Update profile
      const { result } = simnet.callPublicFn(
        contractName,
        "update-player-profile",
        [
          stringAscii("Updated Name"),
          some(stringAscii("https://newavatar.com/pic.jpg"))
        ],
        wallet2
      );

      expect(result).toBeOk(bool(true));
    });
  });

  describe("Game Joining", () => {
    it("should allow players to join active games", () => {
      // Register a game first
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Test Game"),
          stringAscii("A test game for joining"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      // Create player profile
      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("joiner123"),
          stringAscii("Game Joiner"),
          none()
        ],
        wallet1
      );

      // Join the game
      const { result } = simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet1
      );

      expect(result).toBeOk(bool(true));
    });

    it("should prevent joining non-existent games", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(999)],
        wallet1
      );

      expect(result).toBeErr(uint(101)); // ERR_NOT_FOUND
    });

    it("should prevent joining the same game twice", () => {
      // Setup: Register game and create profile
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Duplicate Test Game"),
          stringAscii("Test for duplicate joining"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("duplicateuser"),
          stringAscii("Duplicate User"),
          none()
        ],
        wallet2
      );

      // Join game first time
      simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet2
      );

      // Try to join same game again
      const { result } = simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet2
      );

      expect(result).toBeErr(uint(102)); // ERR_ALREADY_EXISTS
    });
  });

  describe("Game Sessions", () => {
    it("should allow starting game sessions", () => {
      // Setup: Register game, create profile, join game
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Session Test Game"),
          stringAscii("Game for testing sessions"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("sessionplayer"),
          stringAscii("Session Player"),
          none()
        ],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet1
      );

      // Start session
      const { result } = simnet.callPublicFn(
        contractName,
        "start-game-session",
        [uint(1), stringAscii("casual")],
        wallet1
      );

      expect(result).toBeOk(uint(1));
    });

    it("should allow ending game sessions", () => {
      // Setup: Register game, create profile, join game, start session
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("End Session Test"),
          stringAscii("Game for testing session ending"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("endplayer"),
          stringAscii("End Player"),
          none()
        ],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "start-game-session",
        [uint(1), stringAscii("ranked")],
        wallet1
      );

      // End session
      const { result } = simnet.callPublicFn(
        contractName,
        "end-game-session",
        [
          uint(1),
          uint(1500),
          uint(250),
          some(stringAscii("Final boss defeated"))
        ],
        wallet1
      );

      expect(result).toBeOk(bool(true));
    });

    it("should prevent unauthorized users from ending sessions", () => {
      // Setup session by wallet1
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Auth Test Game"),
          stringAscii("Game for testing authorization"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("authplayer"),
          stringAscii("Auth Player"),
          none()
        ],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "start-game-session",
        [uint(1), stringAscii("casual")],
        wallet1
      );

      // Try to end session with different wallet
      const { result } = simnet.callPublicFn(
        contractName,
        "end-game-session",
        [uint(1), uint(1000), uint(100), none()],
        wallet2
      );

      expect(result).toBeErr(uint(100)); // ERR_NOT_AUTHORIZED
    });
  });

  describe("Achievement System", () => {
    it("should allow game developers to create achievements", () => {
      // Register game first
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Achievement Game"),
          stringAscii("Game with achievements"),
          stringAscii("RPG"),
          none()
        ],
        deployer
      );

      // Create achievement
      const { result } = simnet.callPublicFn(
        contractName,
        "create-achievement",
        [
          uint(1),
          stringAscii("First Victory"),
          stringAscii("Win your first battle"),
          stringAscii("common"),
          stringAscii("combat"),
          uint(100),
          stringAscii("win_first_battle"),
          some(stringAscii("https://icons.com/victory.png")),
          bool(false)
        ],
        deployer
      );

      expect(result).toBeOk(uint(1));
    });

    it("should prevent non-developers from creating achievements", () => {
      // Try to create achievement for game owned by deployer, using wallet1
      const { result } = simnet.callPublicFn(
        contractName,
        "create-achievement",
        [
          uint(1),
          stringAscii("Unauthorized Achievement"),
          stringAscii("This should fail"),
          stringAscii("rare"),
          stringAscii("test"),
          uint(200),
          stringAscii("unauthorized"),
          none(),
          bool(false)
        ],
        wallet1
      );

      expect(result).toBeErr(uint(100)); // ERR_NOT_AUTHORIZED
    });

    it("should allow developers to award achievements to players", () => {
      // Setup: Register game, create achievement, create player profile
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Award Test Game"),
          stringAscii("Game for testing awards"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-achievement",
        [
          uint(1),
          stringAscii("Test Achievement"),
          stringAscii("Achievement for testing"),
          stringAscii("common"),
          stringAscii("test"),
          uint(50),
          stringAscii("test_condition"),
          none(),
          bool(false)
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("awardee"),
          stringAscii("Achievement Receiver"),
          none()
        ],
        wallet1
      );

      // Award achievement
      const { result } = simnet.callPublicFn(
        contractName,
        "award-achievement",
        [
          principal(wallet1),
          uint(1),
          none(),
          some(stringAscii("Completed tutorial"))
        ],
        deployer
      );

      expect(result).toBeOk(bool(true));
    });
  });

  describe("Read-Only Functions", () => {
    it("should return game information", () => {
      // Register a game
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Read Test Game"),
          stringAscii("Game for testing reads"),
          stringAscii("Test"),
          some(stringAscii("https://readtest.com"))
        ],
        deployer
      );

      // Read game info
      const { result } = simnet.callReadOnlyFn(
        contractName,
        "get-game-info",
        [uint(1)],
        deployer
      );

      expect(result).toBeSome();
    });

    it("should return player profile information", () => {
      // Create profile
      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("readprofile"),
          stringAscii("Read Profile User"),
          some(stringAscii("https://avatar.com/read.jpg"))
        ],
        wallet1
      );

      // Read profile
      const { result } = simnet.callReadOnlyFn(
        contractName,
        "get-player-profile",
        [principal(wallet1)],
        deployer
      );

      expect(result).toBeSome();
    });

    it("should return contract statistics", () => {
      const { result } = simnet.callReadOnlyFn(
        contractName,
        "get-contract-stats",
        [],
        deployer
      );

      expect(result).toBeTuple();
    });

    it("should check achievement ownership correctly", () => {
      // Setup: Register game, create achievement, create profile, award achievement
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Achievement Check Game"),
          stringAscii("Game for checking achievements"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-achievement",
        [
          uint(1),
          stringAscii("Check Achievement"),
          stringAscii("Achievement to check"),
          stringAscii("rare"),
          stringAscii("test"),
          uint(75),
          stringAscii("check_condition"),
          none(),
          bool(false)
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("checker"),
          stringAscii("Achievement Checker"),
          none()
        ],
        wallet1
      );

      simnet.callPublicFn(
        contractName,
        "award-achievement",
        [principal(wallet1), uint(1), none(), none()],
        deployer
      );

      // Check if player has achievement
      const { result } = simnet.callReadOnlyFn(
        contractName,
        "has-achievement",
        [principal(wallet1), uint(1)],
        deployer
      );

      expect(result).toBeBool(true);

      // Check if different player has achievement (should be false)
      const { result: falseResult } = simnet.callReadOnlyFn(
        contractName,
        "has-achievement",
        [principal(wallet2), uint(1)],
        deployer
      );

      expect(falseResult).toBeBool(false);
    });
  });

  describe("Admin Functions", () => {
    it("should allow contract owner to set platform fee", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "set-platform-fee",
        [uint(7)],
        deployer
      );

      expect(result).toBeOk(bool(true));
    });

    it("should prevent non-owners from setting platform fee", () => {
      const { result } = simnet.callPublicFn(
        contractName,
        "set-platform-fee",
        [uint(8)],
        wallet1
      );

      expect(result).toBeErr(uint(100)); // ERR_NOT_AUTHORIZED
    });

    it("should allow contract owner to verify players", () => {
      // Create player profile
      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("verifyplayer"),
          stringAscii("Player To Verify"),
          none()
        ],
        wallet1
      );

      // Verify player
      const { result } = simnet.callPublicFn(
        contractName,
        "verify-player",
        [principal(wallet1)],
        deployer
      );

      expect(result).toBeOk(bool(true));
    });

    it("should allow contract owner to deactivate games", () => {
      // Register game
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Deactivate Test"),
          stringAscii("Game to be deactivated"),
          stringAscii("Test"),
          none()
        ],
        wallet1
      );

      // Deactivate game
      const { result } = simnet.callPublicFn(
        contractName,
        "deactivate-game",
        [uint(1)],
        deployer
      );

      expect(result).toBeOk(bool(true));
    });

    it("should allow contract owner to ban players from games", () => {
      // Setup: Register game, create profile, join game
      simnet.callPublicFn(
        contractName,
        "register-game",
        [
          stringAscii("Ban Test Game"),
          stringAscii("Game for testing bans"),
          stringAscii("Test"),
          none()
        ],
        deployer
      );

      simnet.callPublicFn(
        contractName,
        "create-player-profile",
        [
          stringAscii("badplayer"),
          stringAscii("Player To Ban"),
          none()
        ],
        wallet2
      );

      simnet.callPublicFn(
        contractName,
        "join-game",
        [uint(1)],
        wallet2
      );

      // Ban player
      const { result } = simnet.callPublicFn(
        contractName,
        "ban-player-from-game",
        [uint(1), principal(wallet2)],
        deployer
      );

      expect(result).toBeOk(bool(true));
    });
  });
});