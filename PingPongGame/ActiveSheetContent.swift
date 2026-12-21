// ActiveSheetContent.swift
//
// The view of a secondary screen. Apple TV gets its own settings list, since
// the touch and mouse layout of the settings doesn't work with focus.

import SwiftUI

/// Shows the presented secondary screen.
struct ActiveSheetContent: View {
    let sheet: ActiveSheet
    var gameState: GameState
    let onDismiss: () -> Void
    /// Opens the Game Center dashboard, or `nil` while no player is signed in.
    var onShowGameCenter: (() -> Void)?

    var body: some View {
        switch sheet {
        case .about:
            AboutView(onDismiss: onDismiss)
        case .options:
            #if os(tvOS)
            TVOptionsView(gameState: gameState, onDismiss: onDismiss)
            #else
            OptionsView(gameState: gameState, onDismiss: onDismiss)
            #endif
        case .stats:
            StatsView(gameState: gameState, onDismiss: onDismiss, onShowGameCenter: onShowGameCenter)
        }
    }
}
