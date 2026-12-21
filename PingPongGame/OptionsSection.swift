// OptionsSection.swift
//
// Titled card that groups related settings on the Options screen.

import SwiftUI

/// A titled card with the retro background used by every Options section.
struct OptionsSection<Content: View>: View {
    let title: LocalizedStringKey
    let content: Content

    init(title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)

            content
        }
        // Every card spans its column, however short its rows are.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RetroCardBackground(colors: [.white.opacity(0.1), .black.opacity(0.18)]))
    }
}
