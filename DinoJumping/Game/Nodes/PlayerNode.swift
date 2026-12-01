import SpriteKit

final class PlayerNode: SKSpriteNode {
    private static let frameCount = 8
    private static let frameSize = CGSize(width: 1.0 / CGFloat(frameCount), height: 1.0)


    init() {
        let initialTexture = PlayerNode.texture(forFrame: 0)
        super.init(texture: initialTexture, color: .clear, size: CGSize(width: 64, height: 64))

        name = "player"
        anchorPoint = CGPoint(x: 0.5, y: 0.5)

        physicsBody = SKPhysicsBody(
            rectangleOf: CGSize(width: 48, height: 56),
            center: CGPoint(x: 0, y: 6)
        )
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = true
        physicsBody?.mass = 1.0
        physicsBody?.restitution = 0
        physicsBody?.linearDamping = 0
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.ground | PhysicsCategory.obstacle
        physicsBody?.contactTestBitMask = PhysicsCategory.obstacle
        physicsBody?.usesPreciseCollisionDetection = true

        startRunningAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    private static func texture(forFrame frame: Int) -> SKTexture {
        let normalizedFrame = CGFloat(frame) / CGFloat(frameCount)
        let rect = CGRect(
            x: normalizedFrame,
            y: 0,
            width: frameSize.width,
            height: frameSize.height
        )
        return SKTexture(rect: rect, in: SKTexture(imageNamed: "dino"))
    }

    func startRunningAnimation(speedMultiplier: CGFloat = 1) {
        removeAction(forKey: "rolling")

        let frames = (0..<Self.frameCount).map { Self.texture(forFrame: $0) }
        let animation = SKAction.animate(
            with: frames,
            timePerFrame: 0.12 / speedMultiplier,
            resize: false,
            restore: false
        )
        run(.repeatForever(animation), withKey: "running")
    }

    func startRollingAnimation() {
        removeAction(forKey: "running")

        let frames = (1...6).map {
            SKTexture(imageNamed: "DinoRoll\($0)")
        }
        frames.forEach { $0.filteringMode = .nearest }

        let animation = SKAction.animate(
            with: frames,
            timePerFrame: 0.06,
            resize: false,
            restore: false
        )
        run(.repeatForever(animation), withKey: "rolling")
    }
}
