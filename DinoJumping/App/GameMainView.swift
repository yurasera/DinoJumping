import SwiftUI
import SpriteKit

struct GameMainView: View {
    @State private var gameScene = DinoGameScene(
        size: CGSize(width: 900, height: 500)
    )
    @State private var gameState: GameState = .ready
    @State private var score = 0
    @State private var highScore = UserDefaults.standard.integer(forKey: "DinoJumping.highScore")

    var body: some View {
        ZStack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                GameViewTheme.background(for: context.date)
            }

            SpriteView(scene: gameScene)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("Permainan Dino Jumping")

            ScoreBoard(score: score, highScore: highScore)

            if gameState == .playing {
                JumpButton {
                    gameScene.jump()
                }
            } else {
                GameOverlay(
                    gameState: gameState,
                    score: score,
                    highScore: highScore,
                    startGame: {
                        gameScene.startGame()
                    },
                    restartGame: {
                        gameScene.restartGame()
                    }
                )
            }
        }
        .ignoresSafeArea()
        .onAppear {
            gameScene.onGameStateChange = { newState in
                gameState = newState
            }
            gameScene.onScoreChange = { newScore, newHighScore in
                score = newScore
                highScore = newHighScore
            }
            gameScene.publishScore()
        }
    }
}

#Preview {
    GameMainView()
}
