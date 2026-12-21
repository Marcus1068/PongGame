// BuiltInControlsHint.swift
//
// The controls hint without a game controller: the keyboard on the Mac and
// touch on iPhone and iPad.

import SwiftUI

/// Names the keyboard or touch controls for the current match.
struct BuiltInControlsHint: View {
    let isTwoPlayers: Bool
    let isFreeMovementEnabled: Bool

    var body: some View {
        #if os(macOS)
        switch (isTwoPlayers, isFreeMovementEnabled) {
        case (true, true): Text(.controlsHintMacTwoPlayersFree)
        case (true, false): Text("Player 1: W/S or ↑↓   •   Player 2: I/K   •   Space pauses")
        case (false, true): Text(.controlsHintMacFree)
        case (false, false): Text("Use W/S or Arrow Keys to move   •   Space pauses")
        }
        #else
        Text(isTwoPlayers ? "Left side controls Player 2   •   Right side controls Player 1" : "Touch and drag to move")
        #endif
    }
}
