import SpriteKit
final class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Nodes

    let player = PlayerNode()
    var ground: GroundNode?
    var sun: SKShapeNode?
    var moon: SKShapeNode?
    var mountains: [SKSpriteNode] = []
    var clouds: [CloudNode] = []

    // MARK: - Game State

    var gameState: GameState = .ready
    var onGameStateChange: ((GameState) -> Void)?
    var onScoreChange: ((Int, Int) -> Void)?

    // MARK: - Physics

    var canJump = true
    let jumpHaptic = UIImpactFeedbackGenerator(style: .medium)
    let landingHaptic = UIImpactFeedbackGenerator(style: .light)
    var groundContactCount = 0

    // MARK: - Score

    var gameStartTime: TimeInterval?
    var score = 0
    var highScore = UserDefaults.standard.integer(
        forKey: "DinoJumping.highScore"
    )

    // MARK: - Gameplay Configuration

    let configuration = GameConfiguration()
    var gameSpeedMultiplier: CGFloat = GameConfiguration()
        .speed.initialMultiplier

    // MARK: - Ground Gap State

    var nextGroundGapScore: Int = GameConfiguration()
        .groundGaps.firstGapScore
    var isWaitingToCreateGroundGap = false

    // MARK: - Initialization

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .aspectFill
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    // MARK: - Scene Setup

    override func didMove(to view: SKView) {
        backgroundColor = GameViewTheme.spriteKitBackground()
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        physicsWorld.contactDelegate = self

        jumpHaptic.prepare()
        landingHaptic.prepare()

        addMoon()
        addSun()
        addMountain()
        startMountainSpawn()
        addClouds()
        addGround()
        addPlayer()
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        updateScore(currentTime: currentTime)
    }
}
