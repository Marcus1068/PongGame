// GameHUDView.swift
//
// This file defines the compact floating toolbar that sits above the gameplay
// screen. It exposes match-level actions such as pausing, starting over,
// replaying the last point, and opening secondary sheets without owning any
// game logic itself.
import SwiftUI

/// Renders the row of high-level gameplay controls shown on top of `PongGameView`.
struct GameHUDView: View {
    var gameState: GameState
    let onReplay: () -> Void
    let onShowStats: () -> Void
    let onShowAbout: () -> Void
    let onShowOptions: () -> Void

    @Environment(\.screenReservations) private var reservations

    var body: some View {
        VStack {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    hudButton(
                        title: String(localized: "New Match"),
                        systemImage: "arrow.counterclockwise",
                        gamepadTarget: .newMatch
                    ) {
                        gameState.resetToMenu()
                    }

                    // Only live gameplay can be paused or resumed; other phases
                    // already own their own overlays and transitions.
                    hudButton(
                        title: gameState.isPaused ? String(localized: "Resume") : String(localized: "Pause"),
                        systemImage: gameState.isPaused ? "play.fill" : "pause.fill"
                    ) {
                        gameState.togglePause()
                    }
                    .disabled(!(gameState.gamePhase == .playing || gameState.gamePhase == .paused))

                    // Replay becomes available only after the scene records the
                    // last scored point for playback.
                    hudButton(title: String(localized: "Replay"), systemImage: "gobackward", gamepadTarget: .replay) {
                        onReplay()
                    }
                    .disabled(!gameState.canReplayLastPoint)

                    hudButton(
                        title: String(localized: "Stats"),
                        systemImage: "chart.bar.fill",
                        gamepadTarget: .stats,
                        action: onShowStats
                    )
                    hudButton(
                        title: String(localized: "About"),
                        systemImage: "info.circle",
                        gamepadTarget: .about,
                        action: onShowAbout
                    )
                    hudButton(
                        title: String(localized: "Settings"),
                        systemImage: "gearshape",
                        gamepadTarget: .settings,
                        action: onShowOptions
                    )
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            #if os(tvOS)
            // Leave room for the focused button's ring and glow.
            .scrollClipDisabled()
            #endif
            .background(.ultraThinMaterial.opacity(0.45), in: Capsule())
            .padding(.top, topPadding)
            #if os(tvOS)
            // The buttons sit at the far left. A full-width focus section lets
            // up from the pause screen's buttons in the middle reach them.
            .frame(maxWidth: .infinity, alignment: .leading)
            .focusSection()
            #endif

            Spacer()
        }
        .padding(.leading, reservations.primaryLeadingMargin)
        .padding(.trailing, reservations.trailingMargin)
    }

    /// Lays the toolbar low enough to avoid colliding with macOS window chrome
    /// while keeping it tucked near the top on iPhone and iPad. On Apple TV
    /// it only shows while paused, beneath the scores.
    private var topPadding: CGFloat {
        #if os(macOS)
        30
        #elseif os(tvOS)
        // Below the score header, which sits at the top of the TV screen.
        150
        #else
        8
        #endif
    }

    /// Creates a consistently styled icon button for the HUD, while leaving
    /// the action behavior to the caller. `gamepadTarget` names the button for
    /// controller selection on the pause screen.
    private func hudButton(
        title: String,
        systemImage: String,
        gamepadTarget: PauseMenuTarget? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HUDButtonLabel(title: title, systemImage: systemImage)
        }
        #if os(tvOS)
        // A custom style keeps tvOS from covering the icon with its platter.
        .buttonStyle(PressScaleButtonStyle())
        #else
        .buttonStyle(.plain)
        .foregroundStyle(.white.opacity(0.75))
        #endif
        .accessibilityLabel(title)
        .gamepadTarget(gamepadTarget, ring: .circle, ringOutset: 0)
    }
}
