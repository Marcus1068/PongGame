// WinnerMainButtons.swift
//
// "Play Again" and "Stats" buttons of the winner screen. The body is a list of
// buttons, so the surrounding stack decides whether they sit in a row or a column.

import SwiftUI

/// The two main actions after a match.
struct WinnerMainButtons: View {
    var gameState: GameState
    let onShowStats: () -> Void

    var body: some View {
        Button("Play Again") {
            withAnimation {
                gameState.resetToMenu()
            }
        }
        .buttonStyle(WinnerCapsuleButtonStyle(colors: [.cyan, .purple], foreground: .white))
        .gamepadTarget(WinnerTarget.playAgain)

        Button("Stats", action: onShowStats)
            .buttonStyle(
                WinnerCapsuleButtonStyle(
                    colors: [.white.opacity(0.16), .white.opacity(0.08)],
                    foreground: .white
                )
            )
            .gamepadTarget(WinnerTarget.stats)
    }
}
