//
//  GameScene+Scoring.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import Foundation
import SpriteKit

extension GameScene {

    // MARK: - Update Score

    func updateScore(currentTime: TimeInterval) {
        guard gameState == .playing else { return }

        if gameStartTime == nil {
            gameStartTime = currentTime
        }

        guard let gameStartTime else { return }

        if player.position.y < -80 {
            showGameOver()
            return
        }

        let updatedScore = Int(
            (currentTime - gameStartTime) * 10
        )

        guard updatedScore > score else { return }

        score = updatedScore

        if score >= configuration.mountainAppearanceScore,
           mountain?.isHidden == true {
            mountain?.isHidden = false
            showMountain()
        }

        // Increase game speed
        if score >= configuration.speed.increaseAtScore,
           gameSpeedMultiplier == configuration.speed.initialMultiplier {

            gameSpeedMultiplier = configuration.speed.increasedMultiplier

            player.startRunningAnimation(
                speedMultiplier: gameSpeedMultiplier
            )

            ground?.speed = gameSpeedMultiplier

            clouds.forEach {
                $0.speed = gameSpeedMultiplier
            }

            enumerateChildNodes(withName: "obstacle") { node, _ in
                node.speed = self.gameSpeedMultiplier
            }
        }

        // Create ground gap
        if score >= nextGroundGapScore {
            if !isWaitingToCreateGroundGap {
                removeAction(forKey: "spawnObstacle")
                isWaitingToCreateGroundGap = true
            }

            createGroundGapWhenClear()
        }

        // Update high score
        if score > highScore {
            highScore = score

            UserDefaults.standard.set(
                highScore,
                forKey: "DinoJumping.highScore"
            )
        }

        publishScore()
    }

    // MARK: - Publish Score

    func publishScore() {
        onScoreChange?(score, highScore)
    }
}
