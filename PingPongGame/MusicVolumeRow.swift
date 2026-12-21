// MusicVolumeRow.swift
//
// The music volume slider in the Settings' audio card.

import SwiftUI

/// Sets how loud the background loop plays.
struct MusicVolumeRow: View {
    @Bindable var gameState: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(.musicVolumeTitle)
                .font(.headline)

            ValueSlider(value: $gameState.musicVolume, range: 0 ... 1, buttonStep: 0.1)
                .accessibilityLabel(Text(.musicVolumeTitle))
                .disabled(!gameState.isMusicEnabled)

            Text(
                gameState.isMusicEnabled
                    ? gameState.musicVolume.formatted(.percent.precision(.fractionLength(0)))
                    : String(localized: "Off")
            )
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
