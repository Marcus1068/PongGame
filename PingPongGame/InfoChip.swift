// InfoChip.swift
//
// Small capsule label with an icon, used for summary tags on the Options,
// Stats and About screens.

import SwiftUI

/// A one-line capsule tag. It never wraps inside itself; place several in a
/// `ChipFlowLayout` so whole chips move to the next line instead.
struct InfoChip: View {
    private let text: Text
    private let symbol: String

    /// Creates a chip whose title is looked up in the string catalog.
    init(_ title: LocalizedStringKey, symbol: String) {
        text = Text(title)
        self.symbol = symbol
    }

    /// Creates a chip for text that is already localized.
    init(verbatim title: String, symbol: String) {
        text = Text(verbatim: title)
        self.symbol = symbol
    }

    var body: some View {
        Label {
            text
        } icon: {
            Image(systemName: symbol)
        }
        .font(.caption.weight(.medium))
        .lineLimit(1)
        .fixedSize()
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.white.opacity(0.14), in: .capsule)
        .foregroundStyle(.white)
    }
}
