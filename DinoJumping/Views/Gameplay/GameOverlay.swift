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

    var body: some View {
        ZStack {
            Color.black.opacity(0.48)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Text("GAME OVER")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Skor: \(score)")
                    .font(.title2.weight(.bold))

                Text("Skor tertinggi: \(highScore)")

                Button("RESTART", action: restartGame)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
            }
            .foregroundStyle(.white)
        }
    }
}
