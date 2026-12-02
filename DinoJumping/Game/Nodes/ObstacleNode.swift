import SpriteKit

final class ObstacleNode: SKSpriteNode {
    init() {
        let frameNames = Bool.random()
            ? ["sawit", "sawit2"]
            : ["sawit3", "sawit4", "sawit5"]
        let frames = frameNames.map(SKTexture.init(imageNamed:))
        frames.forEach { $0.filteringMode = .nearest }

        super.init(
            texture: frames[0],
            color: .clear,
            size: CGSize(width: 60, height: 68)
        )
        name = "obstacle"
        zPosition = 1
        anchorPoint = CGPoint(x: 0.5, y: 0.50)

        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 36, height: 48), center: CGPoint(x: 0, y: -8))
        physicsBody?.isDynamic = true
        physicsBody?.affectedByGravity = true
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = PhysicsCategory.obstacle
        physicsBody?.collisionBitMask = PhysicsCategory.player  | PhysicsCategory.ground
        physicsBody?.contactTestBitMask = PhysicsCategory.player

        run(
            .repeatForever(.animate(with: frames, timePerFrame: 0.38)),
            withKey: "animateObstacle"
        )
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
}
