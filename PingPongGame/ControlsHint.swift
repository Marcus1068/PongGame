// ControlsHint.swift
//
// The short reminder of the controls shown below the court during a match.

import SwiftUI

/// Names the controls for this platform and match. With free movement on, the
/// keyboard and remote hints mention the sideways keys and swipes too.
struct ControlsHint: View {
    let isTwoPlayers: Bool
    let isFreeMovementEnabled: Bool

    var body: some View {
        #if os(macOS)
        Group {
            switch (isTwoPlayers, isFreeMovementEnabled) {
            case (true, true): Text(.controlsHintMacTwoPlayersFree)
            case (true, false): Text("Player 1: W/S or ↑↓   •   Player 2: I/K   •   Space pauses")
            case (false, true): Text(.controlsHintMacFree)
            case (false, false): Text("Use W/S or Arrow Keys to move   •   Space pauses")
            }
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.5))
        #elseif os(tvOS)
        // Fainter than elsewhere: it stays on screen for the whole match.
        Group {
            if isTwoPlayers {
                Text(.tvControlsHintTwoPlayers)
            } else if isFreeMovementEnabled {
                Text(.tvControlsHintFree)
            } else {
                Text(.tvControlsHint)
            }
        }
        .font(.caption)
        .foregroundStyle(.white.opacity(0.3))
        #else
        Text(isTwoPlayers ? "Left side controls Player 2   •   Right side controls Player 1" : "Touch and drag to move")
            .font(.caption)
            .foregroundStyle(.white.opacity(0.5))
        #endif
    }
}
