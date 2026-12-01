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
                .id(ObjectIdentifier(gameScene))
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
                                playClickSound()
                                backToStart()
                            } label: {
                                Image("Home")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30)
                            }

                            ScoreBoard(
                                score: score,
                                highScore: highScore
                            )

                            Spacer()

                            if gameState == .playing || gameState == .paused {
                                Button {
                                    playClickSound()
                                    gameScene.togglePause()
                                } label: {
                                    if (gameState == .paused){
                                        Image("Play")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 30)
                                    } else{
                                        Image("Pause")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 30)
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
                                        Image("Roll")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 58)
                                    }
                                }

                                // Jump
                                Button {
                                    gameScene.jump()
                                } label: {
                                    Image("Jump")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 80)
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
        gameState = .ready
        score = 0

        let newScene = GameScene(
            size: CGSize(width: 900, height: 500)
        )

        newScene.onGameStateChange = { newState in
            gameState = newState
        }

        newScene.onScoreChange = { newScore, newHighScore in
            score = newScore
            highScore = newHighScore
        }

        gameScene = newScene
        appScreen = .start
    }
    
    private func playClickSound() {
        gameScene.run(
            SKAction.playSoundFileNamed(
                "Click.mp3",
                waitForCompletion: false
            )
        )
    }
    
}

#Preview {
    MainView()
}
