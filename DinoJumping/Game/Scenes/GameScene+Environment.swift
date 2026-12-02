//
//  GameScene+Environment.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import Foundation
import SpriteKit

extension GameScene {

    // MARK: - Sun

    func addSun() {
        let sun = SKShapeNode(circleOfRadius: 28)
        sun.setScale(0.5)
        sun.fillColor = SKColor(red: 1.0, green: 0.72, blue: 0.24, alpha: 1)
        sun.strokeColor = SKColor(red: 1.0, green: 0.91, blue: 0.55, alpha: 1)
        sun.lineWidth = 3
        sun.glowWidth = 8

        let glowUp = SKAction.customAction(withDuration: 1.5) { node, progress in
            let value = progress / 1.5
            (node as? SKShapeNode)?.glowWidth = 8 + (value * 8)
        }

        let glowDown = SKAction.customAction(withDuration: 1.5) { node, progress in
            let value = progress / 1.5
            (node as? SKShapeNode)?.glowWidth = 16 - (value * 8)
        }

        let zoomIn = SKAction.scale(to: 1.08, duration: 1.5)
        let zoomOut = SKAction.scale(to: 1.0, duration: 1.5)

        sun.run(
            .repeatForever(
                .sequence([
                    .group([glowUp, zoomIn]),
                    .group([glowDown, zoomOut])
                ])
            ),
            withKey: "sunGlowPulse"
        )

        sun.position = CGPoint(
            x: size.width * 0.82,
            y: size.height * 0.78
        )

        sun.zPosition = -1
        addChild(sun)
        self.sun = sun

        updateSunPosition()

        run(
            .repeatForever(.sequence([
                .wait(forDuration: 1),
                .run { [weak self] in self?.updateSunPosition() }
            ])),
            withKey: "updateSunPosition"
        )
    }

    // MARK: - Moon

    func addMoon() {
        let moon = SKShapeNode(circleOfRadius: 28)
        moon.fillColor = SKColor(red: 0.88, green: 0.92, blue: 1.0, alpha: 1)
        moon.strokeColor = SKColor(red: 0.68, green: 0.76, blue: 0.94, alpha: 1)
        moon.lineWidth = 2
        moon.glowWidth = 5
        moon.zPosition = -1

        addChild(moon)
        self.moon = moon

        moon.run(
            .repeatForever(.rotate(byAngle: -.pi * 2, duration: 90)),
            withKey: "rotateMoon"
        )

        addMoonCrater(to: moon, position: CGPoint(x: -10, y: 8), radius: 6)
        addMoonCrater(to: moon, position: CGPoint(x: 11, y: -7), radius: 8)
        addMoonCrater(to: moon, position: CGPoint(x: 4, y: 17), radius: 3)
    }

    private func addMoonCrater(
        to moon: SKShapeNode,
        position: CGPoint,
        radius: CGFloat
    ) {
        let crater = SKShapeNode(circleOfRadius: radius)
        crater.fillColor = SKColor(red: 0.66, green: 0.72, blue: 0.87, alpha: 0.55)
        crater.strokeColor = .clear
        crater.position = position
        moon.addChild(crater)
    }

    // MARK: - Day and Night

    func updateSunPosition() {
        backgroundColor = GameViewTheme.spriteKitBackground()

        let time = Calendar.current.dateComponents(
            [.hour, .minute, .second],
            from: Date()
        )

        let hour = CGFloat(time.hour ?? 0)
            + CGFloat(time.minute ?? 0) / 60
            + CGFloat(time.second ?? 0) / 3_600

        // Matahari bergerak dari pukul 06.00 sampai 18.00.
        // Dengan rentang 12 jam, titik tertinggi berada sekitar tengah hari.
        let daylightProgress = min(max((hour - 6) / 12, 0), 1)

        sun?.position = CGPoint(
            x: size.width * (0.1 + 0.8 * daylightProgress),
            y: size.height * (0.28 + sin(daylightProgress * .pi) * 0.55)
        )

        let sunScale = 0.5 + (daylightProgress * 0.5)
        sun?.setScale(sunScale)
        sun?.isHidden = hour < 6 || hour >= 18

        let nightProgress = hour >= 18
            ? (hour - 18) / 12
            : (hour + 6) / 12

        moon?.position = CGPoint(
            x: size.width * (0.1 + 0.8 * nightProgress),
            y: size.height * (0.28 + sin(nightProgress * .pi) * 0.55)
        )

        let moonScale = min(0.5 + nightProgress, 1)
        moon?.setScale(moonScale)
        moon?.isHidden = hour >= 6 && hour < 18
    }

    // MARK: - Ground

    func addGround() {
        let terrainSheet = SKTexture(imageNamed: "Terrain")
        terrainSheet.filteringMode = .nearest

        let terrainTile = SKTexture(
            rect: CGRect(
                x: 1.0 / 17.0,
                y: 0,
                width: 1.0 / 17.0,
                height: 1.0 / 5.0
            ),
            in: terrainSheet
        )
        terrainTile.filteringMode = .nearest

        let preGapTile = SKTexture(
            rect: CGRect(
                x: 2.0 / 17.0,
                y: 0,
                width: 1.0 / 17.0,
                height: 1.0 / 5.0
            ),
            in: terrainSheet
        )
        preGapTile.filteringMode = .nearest

        let postGapTile = SKTexture(
            rect: CGRect(
                x: 0,
                y: 0,
                width: 1.0 / 17.0,
                height: 1.0 / 5.0
            ),
            in: terrainSheet
        )
        postGapTile.filteringMode = .nearest

        let ground = GroundNode(
            width: size.width * 2,
            height: 72,
            terrainTexture: terrainTile,
            preGapTexture: preGapTile,
            postGapTexture: postGapTile
        )

        ground.position = CGPoint(x: size.width / 2, y: 36)
        addChild(ground)
        self.ground = ground
    }

    // MARK: - Mountain

    func addMountain() {
        let mountainImages = [
            "Mountain",
            "Mountain2",
            "Mountain3"
        ]

        mountains = (0..<3).map { index in
            let mountain = SKSpriteNode(
                imageNamed: mountainImages.randomElement() ?? "Mountain"
            )
            let width = CGFloat.random(in: size.width * 0.45...size.width * 0.70)

            mountain.size = CGSize(
                width: width,
                height: CGFloat.random(in: size.height * 0.45...size.height * 0.65)
            )
            mountain.position = CGPoint(
                x: size.width * (2.0 + CGFloat(index) * 0.16),
                y: size.height * CGFloat.random(in: 0.18...0.26)
            )
            mountain.zPosition = -2
            mountain.alpha = CGFloat.random(in: 0.72...0.90)
            mountain.isHidden = true

            addChild(mountain)
            return mountain
        }
    }

    // MARK: - Clouds

    func addClouds() {
        let cloudAssets = (1...7)
            .map { String(format: "Clouds_%02d", $0) }
            .shuffled()

        let lanes: [CGFloat] = [
            0.08, 0.31, 0.54, 0.77, 1.02, 1.27, 1.52
        ]

        let heights: [CGFloat] = [
            0.88, 0.70, 0.82, 0.63, 0.91, 0.75, 0.85
        ].shuffled()

        clouds = zip(lanes, heights).enumerated().map { index, layout in
            let (lane, height) = layout
            let width = CGFloat.random(in: 190...280)

            let cloud = CloudNode(
                assetName: cloudAssets[index],
                size: CGSize(
                    width: width,
                    height: width * CloudNode.aspectRatio
                ),
                position: CGPoint(
                    x: size.width * lane,
                    y: size.height * height
                ),
                opacity: CGFloat.random(in: 0.40...0.60)
            )

            addChild(cloud)
            return cloud
        }
    }

    // MARK: - Environment Movement

    func startGroundMovement() {
        let obstacleSpeed = (size.width + 100) / 3

        ground?.startScrolling(
            speed: obstacleSpeed * gameSpeedMultiplier
        )

        clouds.forEach {
            $0.startScrolling(
                speed: obstacleSpeed * gameSpeedMultiplier * 0.18,
                sceneWidth: size.width
            )
        }
    }

    func showMountain() {
        guard !mountains.isEmpty,
              mountains.allSatisfy({ $0.isHidden }) else { return }

        mountains.enumerated().forEach { index, mountain in
            mountain.isHidden = false
            mountain.removeAction(forKey: "scrollMountain")
            mountain.position = CGPoint(
                x: size.width * (2.0 + CGFloat(index) * 0.16),
                y: size.height * CGFloat.random(in: 0.18...0.26)
            )
            mountain.run(
                .sequence([
                    .moveTo(
                        x: size.width * (1.0 + CGFloat(index) * 0.16),
                        duration: 3
                    ),
                    .run { [weak self] in
                        guard index == 0 else { return }
                        self?.startMountainMovement()
                    }
                ]),
                withKey: "enterMountain"
            )
        }
    }

    func startMountainMovement() {
        guard mountains.contains(where: { !$0.isHidden }) else { return }

        let obstacleSpeed = (size.width + 100) / 3
        let mountainSpeed = obstacleSpeed * gameSpeedMultiplier * 0.08
        let mountainMove = SKAction.moveBy(
            x: -size.width,
            y: 0,
            duration: TimeInterval(size.width / mountainSpeed)
        )
        let mountainWrap = SKAction.moveBy(x: size.width, y: 0, duration: 0)

        mountains.forEach { mountain in
            mountain.removeAction(forKey: "scrollMountain")
            mountain.run(
                .repeatForever(.sequence([mountainMove, mountainWrap])),
                withKey: "scrollMountain"
            )
        }
    }

    func resetGround() {
        removeAction(forKey: "restoreGroundGap")

        ground?.resetScrolling()
        ground?.speed = 1

        mountains.forEach { mountain in
            mountain.removeAction(forKey: "scrollMountain")
            mountain.removeAction(forKey: "enterMountain")
            mountain.isHidden = true
        }

        clouds.forEach {
            $0.resetScrolling()
            $0.speed = 1
        }
    }
}
