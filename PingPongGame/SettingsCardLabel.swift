// SettingsCardLabel.swift
//
// Label of the start screen's Settings button: a small sibling of the mode
// cards, with the same glass panel, accent border and glowing icon. Apple TV
// focus and the controller selection light it up like the cards.

import SwiftUI

/// Gear and "Settings" on a small mode-card panel.
struct SettingsCardLabel: View {
    /// The title's cyan-to-purple gradient, bridging the two cards' colors.
    private static let accentColors: [Color] = [.cyan, .purple]

    var body: some View {
        Label {
            Text("Settings")
                .foregroundStyle(.white)
        } icon: {
            Image(systemName: "gearshape.fill")
                .foregroundStyle(
                    LinearGradient(colors: Self.accentColors, startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: .cyan.opacity(0.6), radius: 6)
        }
        .font(.headline)
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(GameModeCardBackground(accentColors: Self.accentColors, cornerRadius: 12))
    }
}
