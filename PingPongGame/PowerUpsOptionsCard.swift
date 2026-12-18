// PowerUpsOptionsCard.swift
//
// Options card with one toggle per power-up type.

import SwiftUI

/// Lets the player turn each power-up type on or off.
struct PowerUpsOptionsCard: View {
    var gameState: GameState

    var body: some View {
        OptionsSection(title: "Power-Ups") {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(PowerUpType.allCases) { powerUp in
                    Toggle(isOn: binding(for: powerUp)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Label(powerUp.title, systemImage: powerUp.symbolName)
                                .font(.headline)
                            Text(powerUp.detail)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .optionsGamepadRow(.powerUp(powerUp))
                }
            }
        }
    }

    /// Creates a Boolean binding for one power-up inside the enabled-power-up
    /// set so each toggle can edit a single option independently.
    private func binding(for powerUp: PowerUpType) -> Binding<Bool> {
        // `GameState` stores enabled power-ups as a set, so each toggle needs a
        // tiny adapter that translates between Set membership and on/off UI.
        Binding(
            get: { gameState.enabledPowerUps.contains(powerUp) },
            set: { isEnabled in
                if isEnabled {
                    gameState.enabledPowerUps.insert(powerUp)
                } else {
                    gameState.enabledPowerUps.remove(powerUp)
                }
            }
        )
    }
}
