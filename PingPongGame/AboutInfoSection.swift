// AboutInfoSection.swift
//
// Titled card used for each section of the About screen.

import SwiftUI

/// A titled card that gives every About section the same framing.
struct AboutInfoSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.white)
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RetroCardBackground(colors: [.white.opacity(0.1), .black.opacity(0.18)]))
    }
}
