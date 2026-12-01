import SwiftUI

struct JumpButton: View {
    let jump: () -> Void

    var body: some View {
        Button(action: jump) {
            Image("Jump")
                .resizable()
                .scaledToFit()
                .frame(width: 30)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Lompat")
    }
}
