// ModeSelectionOverlay.swift
//
// This overlay is the game's start screen that appears before a match begins.
// It summarizes the currently selected rules and preferences, then lets the
// player choose between solo and local multiplayer by calling
// `gameState.startMatch(mode:)`.
import SwiftUI

/// Presents the pre-game mode picker and a quick summary of the current match settings.
struct ModeSelectionOverlay: View {
    var gameState: GameState
    let onShowOptions: () -> Void

    @Environment(\.screenReservations) private var reservations
    @Environment(GamepadMenuInput.self) private var gamepad: GamepadMenuInput?
    /// The controller selection, once the player has moved it.
    @State private var gamepadSelection: StartScreenTarget?

    var body: some View {
        ZStack {
            Color.black.opacity(0.82)
                .ignoresSafeArea()

            Group {
                if reservations.fold != nil {
                    // The fold would cut a centered stack in two, so put the
                    // title and rules on one half and the cards on the other.
                    content(.sideBySide)
                } else {
                    // Prefer the roomy layout, falling back to two columns and
                    // finally scrolling on short displays.
                    ViewThatFits(in: .vertical) {
                        content(.stacked)
                        content(.sideBySide)
                        ScrollView { content(.sideBySide) }
                    }
                }
            }
            .centeredOnDisplay(minimumMargin: reservations.fold == nil ? 24 : 40)
            .padding(.vertical, 24)
        }
        .transition(.opacity)
        .environment(\.gamepadSelection, shownSelection)
        .onGamepadCommand(perform: handle)
    }

    /// The highlighted item: 1 Player until the player moves, and nothing
    /// without a controller.
    private var shownSelection: StartScreenTarget? {
        guard gamepad?.isConnected == true else { return nil }
        return gamepadSelection ?? .initial
    }

    /// A moves into the selected item, Menu opens the settings.
    private func handle(_ command: GamepadMenuCommand) {
        switch command {
        case .moveUp, .moveDown, .moveLeft, .moveRight:
            gamepadSelection = StartScreenTarget.moved(from: shownSelection, by: command)
        case .activate:
            switch shownSelection ?? .initial {
            case .settings:
                onShowOptions()
            case .mode(let mode):
                withAnimation(.easeIn(duration: 0.25)) {
                    gameState.startMatch(mode: mode)
                }
            }
        case .menu:
            onShowOptions()
        case .back:
            break
        }
    }

    private func content(_ arrangement: ModeSelectionContent.Arrangement) -> ModeSelectionContent {
        ModeSelectionContent(gameState: gameState, arrangement: arrangement, onShowOptions: onShowOptions)
    }
}

#Preview("Landscape", traits: .landscapeLeft) {
    ModeSelectionOverlay(gameState: GameState(), onShowOptions: { })
}
