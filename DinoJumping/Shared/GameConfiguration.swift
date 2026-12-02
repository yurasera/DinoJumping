import Foundation

struct GameConfiguration {
    struct ObstacleSettings {
        let initialSpawnDelay: ClosedRange<TimeInterval> = 1.4...2.8
        let spawnDelayRange: ClosedRange<TimeInterval> = 0.9...1.8
        let spawnDelayIncreaseAtScore = 100
        let meteorSpawnChance: Double = 0.5
        let meteorMinimumScore = 20
        // Meteor terbang rendah, dekat area kepala pemain.
        let meteorYRange: ClosedRange<CGFloat> = 125...155
        let groundObstacleY: CGFloat = 94
        let travelDuration: TimeInterval = 3
    }

    struct GroundGapSettings {
        let firstGapScore = 100
        let scoreInterval = 20
        let obstacleClearance: CGFloat = 560
        let obstacleAfterGapClearance: CGFloat = 440
        let exitPadding: CGFloat = 64
    }

    struct SpeedSettings {
        let initialMultiplier: CGFloat = 0.9
        let increaseAtScore = 300
        let increasedMultiplier: CGFloat = 1.25
    }

    struct MountainSettings {
        let spawnDelayRange: ClosedRange<TimeInterval> = 30...45
        let maximumActiveMountains = 5
    }

    let obstacles = ObstacleSettings()
    let groundGaps = GroundGapSettings()
    let speed = SpeedSettings()
    let mountains = MountainSettings()
    let mountainAppearanceScore = 10
}
