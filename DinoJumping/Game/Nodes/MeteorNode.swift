import SpriteKit

final class MeteorNode: SKNode {
    private let meteorSize = CGSize(width: 58, height: 58)

    override init() {
        super.init()

        name = "obstacle"
        zPosition = 2

        let textures = ["Meteor1", "Meteor2", "Meteor3"].map { assetName in
            let texture = SKTexture(imageNamed: assetName)
            texture.filteringMode = .nearest
            return texture
        }

        let meteor = SKSpriteNode(texture: textures[0])
        meteor.size = meteorSize
        addChild(meteor)

        let animation = SKAction.animate(
            with: textures,
            timePerFrame: 0.12,
            resize: false,
            restore: false
        )
        meteor.run(
            .repeatForever(animation),
            withKey: "meteorAnimation"
        )

        physicsBody = SKPhysicsBody(circleOfRadius: meteorSize.width * 0.25)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.obstacle
        physicsBody?.collisionBitMask = PhysicsCategory.player
        physicsBody?.contactTestBitMask = PhysicsCategory.player

    }

    func setCollisionEnabled(_ enabled: Bool) {
        physicsBody?.collisionBitMask = enabled
            ? PhysicsCategory.player
            : 0
        physicsBody?.contactTestBitMask = enabled
            ? PhysicsCategory.player
            : 0
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
}
