//
//  GameScene+Physics.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import Foundation
import SpriteKit
import UIKit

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
        
        let jumpSound = SKAction.playSoundFileNamed(
            "Jump.mp3",
            waitForCompletion: false
        )
        run(jumpSound)

        let groundY = player.position.y
        let jumpHeight: CGFloat = 105
        let jumpDuration: TimeInterval = 0.55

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

    // MARK: - Roll

    func roll() {
        guard gameState == .playing,
              player.action(forKey: "roll") == nil else {
            return
        }

        let originalYScale = player.yScale
        setMeteorCollisionsEnabled(false)
        player.startRollingAnimation()
        
        let rollSound = SKAction.playSoundFileNamed(
            "Roll.mp3",
            waitForCompletion: false
        )
        run(rollSound)

        let rollAnimation = SKAction.scaleY(
            to: originalYScale * 0.75,
            duration: 0.12
        )
        let restore = SKAction.scaleY(
            to: originalYScale,
            duration: 0.12
        )
        let resumeRunning = SKAction.run { [weak self] in
            guard let self else { return }

            self.setMeteorCollisionsEnabled(true)
            self.player.startRunningAnimation(
                speedMultiplier: self.gameSpeedMultiplier
            )
        }

        player.run(
            .sequence([
                rollAnimation,
                .wait(forDuration: 0.44),
                restore,
                resumeRunning
            ]),
            withKey: "roll"
        )
    }

    // MARK: - Attack

    func attack() {
        guard gameState == .playing else { return }

        let slash = SKShapeNode(
            rectOf: CGSize(width: 42, height: 6),
            cornerRadius: 3
        )
        slash.name = "attackEffect"
        slash.fillColor = .white
        slash.strokeColor = .clear
        slash.alpha = 0.9
        slash.zRotation = -.pi / 5
        slash.position = CGPoint(
            x: player.position.x + 38,
            y: player.position.y + 10
        )
        slash.zPosition = player.zPosition + 1
        addChild(slash)

        slash.run(
            .sequence([
                .group([
                    .moveBy(x: 42, y: 0, duration: 0.14),
                    .fadeOut(withDuration: 0.14)
                ]),
                .removeFromParent()
            ])
        )
    }

    // MARK: - Pause

    func togglePause() {
        switch gameState {
        case .playing:
            gameState = .paused
            onGameStateChange?(.paused)
            isPaused = true

        case .paused:
            isPaused = false
            gameState = .playing
            onGameStateChange?(.playing)

        default:
            break
        }
    }

    private func setMeteorCollisionsEnabled(_ enabled: Bool) {
        enumerateChildNodes(withName: "obstacle") { node, _ in
            (node as? MeteorNode)?.setCollisionEnabled(enabled)
        }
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
            let isMeteor = contact.bodyA.node is MeteorNode
                || contact.bodyB.node is MeteorNode

            if isMeteor,
               player.action(forKey: "roll") != nil {
                return
            }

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

        gameOverHaptic()
        
        let gameOverSound = SKAction.playSoundFileNamed(
            "GameOver.mp3",
            waitForCompletion: false
        )
        run(gameOverSound)
     
        gameState = .gameOver
        onGameStateChange?(.gameOver)

        gameStartTime = nil
        publishScore()

        removeAction(forKey: "spawnObstacle")
        removeAction(forKey: "restoreGroundGap")
        removeAction(forKey: "mountainSpawn")

        ground?.stopScrolling()
        clouds.forEach {
            $0.stopScrolling()
        }

        enumerateChildNodes(withName: "obstacle") { node, _ in
            node.removeAllActions()
        }

        player.removeAction(forKey: "running")
        player.removeAction(forKey: "rolling")
        player.removeAction(forKey: "jump")

        player.physicsBody?.isDynamic = false
        player.physicsBody?.velocity = .zero
    }
    
    // MARK: - Game Over Haptic

    func gameOverHaptic() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()

        generator.notificationOccurred(.error)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            generator.notificationOccurred(.error)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            generator.notificationOccurred(.error)
        }
    }
}
