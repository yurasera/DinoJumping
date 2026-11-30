//
//  GameScene+Physics.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import Foundation
import SpriteKit

extension GameScene {

    // MARK: - Jump

    func jump() {
        guard gameState == .playing,
              canJump,
              player.action(forKey: "jump") == nil else {
            return
        }

        canJump = false

        jumpHaptic.impactOccurred()
        jumpHaptic.prepare()

        let groundY = player.position.y
        let jumpHeight: CGFloat = 105
        let jumpDuration: TimeInterval = 0.55

        player.physicsBody?.isDynamic = false

        let jump = SKAction.customAction(
            withDuration: jumpDuration
        ) { node, elapsedTime in

            let progress = min(
                max(elapsedTime / jumpDuration, 0),
                1
            )

            let arc = 4 * progress * (1 - progress)

            node.position.y = groundY + jumpHeight * arc
        }

        let resumePhysics = SKAction.run { [weak self] in
            self?.player.position.y = groundY
            self?.player.physicsBody?.isDynamic = true

            self?.landingHaptic.impactOccurred()
            self?.landingHaptic.prepare()
        }

        player.run(
            .sequence([
                jump,
                resumePhysics
            ]),
            withKey: "jump"
        )
    }

    // MARK: - Collision Begins

    func didBegin(_ contact: SKPhysicsContact) {
        let names = [
            contact.bodyA.node?.name,
            contact.bodyB.node?.name
        ]

        if names.contains("ground") {
            groundContactCount += 1
            canJump = true
        }

        if names.contains("obstacle") {
            showGameOver()
        }
    }

    // MARK: - Collision Ends

    func didEnd(_ contact: SKPhysicsContact) {
        let names = [
            contact.bodyA.node?.name,
            contact.bodyB.node?.name
        ]

        if names.contains("ground") {
            groundContactCount = max(
                groundContactCount - 1,
                0
            )

            canJump = groundContactCount > 0
        }
    }

    // MARK: - Game Over

    func showGameOver() {
        guard gameState == .playing else { return }

        gameState = .gameOver
        onGameStateChange?(.gameOver)

        gameStartTime = nil
        publishScore()

        removeAction(forKey: "spawnObstacle")
        removeAction(forKey: "restoreGroundGap")

        ground?.stopScrolling()
        clouds.forEach {
            $0.stopScrolling()
        }

        enumerateChildNodes(withName: "obstacle") { node, _ in
            node.removeAllActions()
        }

        player.removeAction(forKey: "running")
        player.removeAction(forKey: "jump")

        player.physicsBody?.isDynamic = false
        player.physicsBody?.velocity = .zero
    }
}
