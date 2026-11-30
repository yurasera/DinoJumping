//
//  DinoAnimationView.swift
//  DinoJumping
//
//  Created by Yuhaya Lissera on 01/12/26.
//


import SwiftUI
internal import Combine

struct DinoAnimationView: View {

    @State private var currentFrame = 0

    private let totalFrames = 8
    private let frameDuration = 0.12

    var body: some View {

        GeometryReader { geometry in

            let frameWidth = geometry.size.width
            let frameHeight = geometry.size.height

            Image("dino")
                .resizable()
                .interpolation(.none)
                .frame(
                    width: frameWidth * CGFloat(totalFrames),
                    height: frameHeight
                )
                .offset(
                    x: -frameWidth * CGFloat(currentFrame)
                )
                .frame(
                    width: frameWidth,
                    height: frameHeight,
                    alignment: .leading
                )
                .clipped()
                .onReceive(
                    Timer.publish(
                        every: frameDuration,
                        on: .main,
                        in: .common
                    ).autoconnect()
                ) { _ in

                    currentFrame = (currentFrame + 1) % totalFrames
                }
        }
    }
}

#Preview {
    DinoAnimationView()
}
