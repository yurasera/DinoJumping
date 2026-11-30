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
                ZStack {
                    // GAME OVER OVERLAY
                    if gameState == .gameOver {
                        GameOverlay(
                            score: score,
                            highScore: highScore,
                            restartGame: {
                                gameScene.restartGame()
                            }
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .zIndex(1)
                    }

                    // GAME UI
                    VStack {
                        HStack(alignment: .top) {
                            Button {
                                backToStart()
                            } label: {
                                Image(systemName: "house.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(
                                        Color.black.opacity(0.5),
                                        in: RoundedRectangle(cornerRadius: 12)
                                    )
                            }

                            ScoreBoard(
                                score: score,
                                highScore: highScore
                            )
                        }

                        Spacer()

                        if gameState == .playing {
                            JumpButton {
                                gameScene.jump()
                            }
                        }
                    }
                    .padding(24)
                    .zIndex(0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
    
    private func backToStart() {
        gameScene.removeAllActions()
        gameScene.removeAllChildren()
        
        gameState = .ready
        score = 0
        appScreen = .start
        
        gameScene = GameScene(size: CGSize(width: 900, height: 500))
        
        gameScene.onGameStateChange = { newState in
            gameState = newState
        }
        
        gameScene.onScoreChange = { newScore, newHighScore in
            score = newScore
            highScore = newHighScore
        }
    }
    
}

#Preview {
    MainView()
}
