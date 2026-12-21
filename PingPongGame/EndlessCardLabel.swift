// EndlessCardLabel.swift
//
// Label of the start screen's Endless button, a small mode card below the
// two match cards, in the same glass style as Settings.

import SwiftUI

/// Infinity sign and "Endless" on a small mode-card panel.
struct EndlessCardLabel: View {
    /// Warm colors set the practice mode apart from the two match cards.
    private static let accentColors: [Color] = [.orange, .pink]

    var body: some View {
        Label {
            Text(.modeEndlessTitle)
                .foregroundStyle(.white)
        } icon: {
            Image(systemName: GameMode.endless.symbolName)
                .foregroundStyle(
                    LinearGradient(colors: Self.accentColors, startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: .orange.opacity(0.6), radius: 6)
        }
        .font(.headline)
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(GameModeCardBackground(accentColors: Self.accentColors, cornerRadius: 12))
        .accessibilityHint(Text(.modeEndlessSubtitle))
    }
}
