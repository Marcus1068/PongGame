// AboutLinkButton.swift
//
// Capsule button on the About screen that opens a web page in the browser.

import SwiftUI

/// A capsule button that opens a web page.
struct AboutLinkButton: View {
    let title: LocalizedStringResource
    let symbol: String
    let destination: URL

    var body: some View {
        Link(destination: destination) {
            Label {
                Text(title)
            } icon: {
                Image(systemName: symbol)
            }
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .fixedSize()
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .tint(.cyan)
    }
}
