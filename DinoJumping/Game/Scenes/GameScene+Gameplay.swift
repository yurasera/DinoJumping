//
//  GameScene+Gameplay.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import Foundation
import SpriteKit

extension GameScene {

    // MARK: - Obstacles

    func addObstacle() {
        removeAction(forKey: "spawnObstacle")
        spawnObstacle()
        scheduleNextObstacle()
    }

    func scheduleNextObstacle() {
        let wait = SKAction.wait(
            forDuration: ObstacleNode.nextSpawnDelay()
        )

        let schedule = SKAction.run { [weak self] in
            guard let self,
                  self.gameState == .playing else { return }

            self.spawnObstacle()
            self.scheduleNextObstacle()
        }

        run(
            .sequence([wait, schedule]),
            withKey: "spawnObstacle"
        )
    }

    func resumeObstacleSpawning(after delay: TimeInterval) {
        let resume = SKAction.run { [weak self] in
            guard let self,
                  self.gameState == .playing else { return }

            self.spawnObstacle()
            self.scheduleNextObstacle()
        }

        run(
            .sequence([
                .wait(forDuration: delay),
                resume
            ]),
            withKey: "spawnObstacle"
        )
    }

    func spawnObstacle() {
        guard gameState == .playing else { return }

        let isMeteor = score >= 200 && Bool.random()

        let obstacle: SKNode
        let obstacleY: CGFloat

        if isMeteor {
            obstacle = MeteorNode()
            obstacleY = CGFloat.random(in: 170...220)
        } else {
            obstacle = ObstacleNode()
            obstacleY = 98
        }

        obstacle.name = "obstacle"
        obstacle.position = CGPoint(
            x: size.width + 50,
            y: obstacleY
        )

        addChild(obstacle)

        obstacle.run(.sequence([
            .moveTo(
                x: -80,
                duration: 3 / gameSpeedMultiplier
            ),
            .removeFromParent()
        ]))
    }

    // MARK: - Ground Gaps

    func createGroundGapWhenClear() {
        guard isWaitingToCreateGroundGap else { return }

        var hasObstacleTooClose = false

        enumerateChildNodes(withName: "obstacle") { node, _ in
            if node.position.x > self.size.width - self.groundGapClearance {
                hasObstacleTooClose = true
            }
        }

        guard !hasObstacleTooClose else { return }

        ground?.createGapAtRightEdge(sceneWidth: size.width)

        nextGroundGapScore = score + groundGapScoreInterval
        isWaitingToCreateGroundGap = false

        let scrollSpeed = (size.width + 100) / 3
            * gameSpeedMultiplier

        restoreGroundGap(
            after: TimeInterval(
                (size.width + groundGapExitPadding) / scrollSpeed
            )
        )

        resumeObstacleSpawning(
            after: TimeInterval(
                obstacleAfterGapClearance / scrollSpeed
            )
        )
    }

    func restoreGroundGap(after delay: TimeInterval) {
        let restore = SKAction.run { [weak self] in
            self?.ground?.restoreGap()
        }

        run(
            .sequence([
                .wait(forDuration: delay),
                restore
            ]),
            withKey: "restoreGroundGap"
        )
    }

    // MARK: - Player Setup

    func addPlayer() {
        guard player.parent == nil else { return }

        player.position = CGPoint(
            x: size.width * 0.18,
            y: 105
        )

        addChild(player)
    }

    // MARK: - Start Game

    func startGame() {
        gameState = .playing
        onGameStateChange?(.playing)

        score = 0
        gameStartTime = nil
        gameSpeedMultiplier = 1
        nextGroundGapScore = 100
        isWaitingToCreateGroundGap = false
        groundContactCount = 0

        publishScore()

        canJump = true

        player.physicsBody?.isDynamic = true
        player.physicsBody?.velocity = .zero

        player.startRunningAnimation(
            speedMultiplier: gameSpeedMultiplier
        )

        startGroundMovement()
        addObstacle()
    }

    // MARK: - Restart Game

    func restartGame() {
        enumerateChildNodes(withName: "obstacle") { node, _ in
            node.removeFromParent()
        }

        player.removeAction(forKey: "jump")

        player.position = CGPoint(
            x: size.width * 0.18,
            y: 105
        )

        player.physicsBody?.isDynamic = true
        player.physicsBody?.velocity = .zero
        player.colorBlendFactor = 0

        resetGround()
        startGame()
    }
}
