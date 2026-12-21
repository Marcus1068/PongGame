// SmallCardLabel.swift
//
// Label of the start screen's small buttons, Settings and, on the Mac, Quit:
// small siblings of the mode cards, with the same glass panel, accent border
// and glowing icon. Apple TV focus and the controller selection light them
// up like the cards.

import SwiftUI

/// An icon and a title on a small mode-card panel.
struct SmallCardLabel: View {
    let title: LocalizedStringResource
    let systemImage: String
    /// The border and icon gradient.
    let accentColors: [Color]

    var body: some View {
        Label {
            Text(title)
                .foregroundStyle(.white)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(
                    LinearGradient(colors: accentColors, startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: (accentColors.first ?? .white).opacity(0.6), radius: 6)
        }
        .font(.headline)
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(GameModeCardBackground(accentColors: accentColors, cornerRadius: 12))
    }
}
