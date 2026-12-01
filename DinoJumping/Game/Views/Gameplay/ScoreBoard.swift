//
//  ScoreBoard.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 28/11/26.
//
import SwiftUI

struct ScoreBoard: View {
    let score: Int
    let highScore: Int

    var body: some View {
        VStack {
            HStack {
                scoreLabel(title: "SCORE: ", value: score)
                scoreLabel(title: "HIGHSCORE: ", value: highScore)
                Spacer()
            }
            .padding(.horizontal, 24)

            Spacer()
        }
        .allowsHitTesting(false)
    }

    private func scoreLabel(title: String, value: Int) -> some View {
        HStack(spacing: 2) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.8))
            Text("\(value)")
                .font(.caption2.monospacedDigit().weight(.bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
    }
}
