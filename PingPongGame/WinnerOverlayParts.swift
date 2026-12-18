// WinnerOverlayParts.swift
//
// Building blocks of the end-of-match screen. `WinnerOverlay` stacks them in
// one column when there is room, and places them side by side on short
// displays or when a dual-screen iPhone is folded.
import SwiftUI

/// Trophy and "<name> Wins!" headline.
struct WinnerHeadline: View {
    let winner: WinnerSide
    var gameState: GameState

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 74))
                .foregroundStyle(
                    LinearGradient(
                        colors: winner == .playerOne ? [.cyan, .blue] : [.purple, .pink],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .accessibilityHidden(true)

            WinnerHeadlineText(
                text: String(localized: "\(gameState.gameMode.displayName(for: winner)) Wins!"),
                colors: winner == .playerOne ? [.cyan, .blue] : [.purple, .pink]
            )
        }
    }
}

/// Final score, match highlights, and the next-step buttons.
struct WinnerActions: View {
    var gameState: GameState
    let onReplay: () -> Void
    let onShowStats: () -> Void

    /// Gap between the buttons. Apple TV enlarges and outlines the focused
    /// button, so it needs more room to keep the buttons apart.
    #if os(tvOS)
    private static let buttonSpacing: CGFloat = 28
    #else
    private static let buttonSpacing: CGFloat = 12
    #endif

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                Text(String(localized: "Final Score: \(gameState.playerScore) - \(gameState.opponentScore)"))
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.95))
                WinnerMatchHighlights(stats: gameState.currentMatchStats)
            }

            // Side by side when both buttons fit, otherwise one above the other.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Self.buttonSpacing) {
                    WinnerMainButtons(gameState: gameState, onShowStats: onShowStats)
                }
                VStack(spacing: Self.buttonSpacing) {
                    WinnerMainButtons(gameState: gameState, onShowStats: onShowStats)
                }
            }

            if gameState.canReplayLastPoint {
                Button("Replay Last Point", action: onReplay)
                    .buttonStyle(WinnerCapsuleButtonStyle(colors: [.orange, .pink], foreground: .white))
                    .gamepadTarget(WinnerTarget.replay)
            }
        }
    }
}

/// Arranges the winner parts either in one column or in two.
struct WinnerContent: View {
    /// How the parts are arranged.
    enum Arrangement {
        /// Headline above the actions, for tall displays.
        case stacked
        /// Headline on the leading side, actions on the trailing side.
        case sideBySide
    }

    let winner: WinnerSide
    var gameState: GameState
    let arrangement: Arrangement
    let onReplay: () -> Void
    let onShowStats: () -> Void

    @Environment(\.screenReservations) private var reservations

    var body: some View {
        switch arrangement {
        case .stacked:
            VStack(spacing: 24) {
                WinnerHeadline(winner: winner, gameState: gameState)
                WinnerActions(gameState: gameState, onReplay: onReplay, onShowStats: onShowStats)
            }
        case .sideBySide:
            HStack(spacing: max(32, reservations.foldWidth)) {
                WinnerHeadline(winner: winner, gameState: gameState)
                    .frame(maxWidth: .infinity)
                WinnerActions(gameState: gameState, onReplay: onReplay, onShowStats: onShowStats)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview("Narrow columns", traits: .landscapeLeft) {
    // About the width of one half of a folded dual-screen iPhone per column.
    WinnerContent(
        winner: .playerTwo,
        gameState: GameState(),
        arrangement: .sideBySide,
        onReplay: { },
        onShowStats: { }
    )
    .frame(width: 640)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.black)
}
