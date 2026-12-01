//
//  StartView.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 28/11/26.
//


import SwiftUI

struct CloudNodeView: View {
    let assetName: String

    var body: some View {
        Image(assetName)
            .resizable()
            .scaledToFit()
            .frame(width: 220)
            .opacity(0.55)
    }
}

struct StartView: View {
    let highScore: Int
    let startGame: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                    colors: [
                        Color(red: 0.55, green: 0.75, blue: 0.88),
                        Color(red: 0.82, green: 0.89, blue: 0.91)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

            CloudNodeView(assetName: "Clouds_01")
                .position(x: 120, y: 100)

            HStack {
                VStack{
                    // Dino Illustration
//                    DinoAnimationView()
//                        .frame(width: 150, height: 150)
//                        .padding(.trailing, 28)
//                        .allowsHitTesting(false)
                    Image("StartView")
                        .resizable()
                        .scaledToFit()
                }
                VStack(spacing: 20) {
                    Spacer()
                    // Game Title
                    VStack(spacing: 8) {
                        Text("THE ADVENTURE BEGINS")
                            .font(.caption.weight(.bold))
                            .tracking(3)
                            .opacity(0.7)
                        Text("DINO JUMPING")
                            .font(.system(
                                size: 42,
                                weight: .black,
                                design: .rounded
                            ))
                            .foregroundStyle(.black)
                    }
                    .foregroundStyle(.black)
                    
                    // High Score
                    VStack(spacing: 6) {
                        Text("HIGH SCORE")
                            .font(.caption.weight(.bold))
                            .opacity(0.7)
                            .foregroundStyle(.black)
                        
                        Text("\(highScore)")
                            .font(.title.weight(.black))
                            .monospacedDigit()
                            .foregroundStyle(.black)
                    }
                    .foregroundStyle(.white)
                    // Play Button
                    Button {
                        startGame()
                    } label: {
                        HStack(spacing: 6) {
                            Image("Play")
                                .resizable()
                                .scaledToFit()
                            
                            Text("PLAY GAME")
                                .fontWeight(.black)
                        }
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(maxWidth: 260)
                        .padding(.vertical, 18)
                        .background(
                            Color.orange,
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                        .contentShape(Rectangle())
                    }
                    Text("Tap to jump · Avoid obstacles")
                        .font(.caption)
                        .foregroundStyle(.black.opacity(0.7))
                    
                    Spacer()
                }
                .padding(24)
            }
        }
    }
}

#Preview {
    StartView(
        highScore: 1200,
        startGame: {}
    )
}
