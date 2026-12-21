// AudioOptionsCard.swift
//
// The Settings card for sound effects and music.

import SwiftUI

/// Switches and volumes for the game sounds and the background music.
struct AudioOptionsCard: View {
    @Bindable var gameState: GameState

    var body: some View {
        OptionsSection(title: "Audio") {
            VStack(alignment: .leading, spacing: 14) {
                SettingsToggleRow(
                    title: "Sound Effects",
                    subtitle: "Enable synthesized paddle hits, wall bounces, and celebration sounds.",
                    isOn: $gameState.isSoundEnabled
                )
                .optionsGamepadRow(.sound)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Volume")
                        .font(.headline)

                    ValueSlider(value: $gameState.soundVolume, range: 0 ... 1, buttonStep: 0.1)
                        .accessibilityLabel("Volume")
                        .disabled(!gameState.isSoundEnabled)

                    Text(
                        gameState.isSoundEnabled
                            ? gameState.soundVolume.formatted(.percent.precision(.fractionLength(0)))
                            : String(localized: "Muted")
                    )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .optionsGamepadRow(.volume)

                SettingsToggleRow(
                    title: .musicTitle,
                    detail: .musicDetail,
                    isOn: $gameState.isMusicEnabled
                )
                .optionsGamepadRow(.music)

                MusicVolumeRow(gameState: gameState)
                    .optionsGamepadRow(.musicVolume)
            }
        }
    }
}
