//
//  GameOverlay.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 21/11/26.
//

import SwiftUI

struct GameOverlay: View {
    let score: Int
    let highScore: Int
    let restartGame: () -> Void
    let backToStart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("GAME OVER")
                    .font(.title)
                    .fontWeight(.black)

                VStack(spacing: 8) {
                    Text("Score")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))

                    Text("\(score)")
                        .font(.system(size: 36, weight: .black, design: .monospaced))

                    Text("Highscore: \(highScore)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.yellow)
                }

                HStack {
                    Button {
                        backToStart()
                    } label: {
                        Image(systemName: "house.fill")
                            .font(.title2.weight(.bold))
                            .padding(14)
                            .foregroundStyle(.black)
                            .background(.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: restartGame) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2.weight(.bold))
                            .padding(14)
                            .foregroundStyle(.black)
                            .background(.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .foregroundStyle(.white)
            .padding(28)
            .frame(maxWidth: 300)
            .background {
                Image("GameOver")
                    .resizable()
                    .scaledToFill()
            }
        }
    }
}
