// EndlessCardButton.swift
//
// The start screen's Endless button below the match cards. It starts a
// practice run against the wall right away.

import SwiftUI

/// Small card that starts an Endless run.
struct EndlessCardButton: View {
    var gameState: GameState

    var body: some View {
        Button {
            withAnimation(.easeIn(duration: 0.25)) {
                gameState.startMatch(mode: .endless)
            }
        } label: {
            EndlessCardLabel()
        }
        // Presses like the other cards; on Apple TV the custom style also
        // keeps the system platter from covering the label.
        .buttonStyle(PressScaleButtonStyle())
        .gamepadTarget(StartScreenTarget.mode(.endless))
    }
}
