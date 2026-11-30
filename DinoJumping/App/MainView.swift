import SwiftUI
import SpriteKit

struct MainView: View {
    @State private var gameScene = GameScene(
        size: CGSize(width: 900, height: 500)
    )
    @State private var appScreen: AppScreen = .start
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
                .allowsHitTesting(appScreen == .game)

            if appScreen == .start {
                StartView(
                    highScore: highScore,
                    startGame: {
                        print("START BUTTON PRESSED")

                        appScreen = .game

                        DispatchQueue.main.async {
                            gameScene.startGame()
                        }
                    }
                )
            } else {
                ScoreBoard(score: score, highScore: highScore)

                if gameState == .playing {
                    JumpButton {
                        gameScene.jump()
                    }
                } else if gameState == .gameOver {
                    GameOverlay(
                        score: score,
                        highScore: highScore,
                        restartGame: {
                            gameScene.restartGame()
                        }
                    )
                }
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
    MainView()
}
