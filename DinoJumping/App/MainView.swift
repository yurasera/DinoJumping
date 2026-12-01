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
                            },
                            backToStart: {
                                backToStart()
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

                            Spacer()

                            if gameState == .playing || gameState == .paused {
                                Button {
                                    gameScene.togglePause()
                                } label: {
                                    Image(
                                        systemName: gameState == .paused
                                            ? "play.fill"
                                            : "pause.fill"
                                    )
                                    .font(.headline.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        Color.black.opacity(0.5),
                                        in: Circle()
                                    )
                                    .overlay {
                                        Circle()
                                            .stroke(
                                                .white.opacity(0.55),
                                                lineWidth: 1
                                            )
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(
                                    gameState == .paused
                                        ? "Lanjutkan permainan"
                                        : "Jeda permainan"
                                )
                            }
                        }

                        Spacer()

                        if gameState == .playing {
                            HStack(alignment: .bottom, spacing: 16) {

                                // Roll dan Attack
                                VStack(spacing: 14) {
//                                    Button {
//                                        gameScene.attack()
//                                    } label: {
//                                        Image(systemName: "burst.fill")
//                                            .font(.title3.bold())
//                                            .foregroundStyle(.white)
//                                            .frame(width: 58, height: 58)
//                                            .background(.red, in: Circle())
//                                            .overlay {
//                                                Circle().stroke(.white.opacity(0.7), lineWidth: 2)
//                                            }
//                                    }

                                    Button {
                                        gameScene.roll()
                                    } label: {
                                        Image(systemName: "arrow.down")
                                            .font(.title3.bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 58, height: 58)
                                            .background(.blue, in: Circle())
                                            .overlay {
                                                Circle().stroke(.white.opacity(0.7), lineWidth: 2)
                                            }
                                    }
                                }

                                // Jump
                                Button {
                                    gameScene.jump()
                                } label: {
                                    Image(systemName: "arrow.up")
                                        .font(.largeTitle.bold())
                                        .foregroundStyle(.white)
                                        .frame(width: 80, height: 80)
                                        .background(.orange, in: Circle())
                                        .overlay {
                                            Circle().stroke(.white.opacity(0.8), lineWidth: 3)
                                        }
                                }
                            }
                            .padding(.trailing, 40)
                            .padding(.bottom, 40)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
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
    
    private func gameplayButton(
        title: String,
        systemImage: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 88, height: 42)
                .background(
                    color.opacity(0.78),
                    in: Capsule()
                )
                .overlay {
                    Capsule()
                        .stroke(.white.opacity(0.45), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.22), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    func backToStart() {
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
