// TVScrollStop.swift
//
// Read-only pages such as Stats and About have nothing focusable, so on Apple
// TV the remote couldn't scroll them. Each card becomes a stop for the focus:
// moving down goes from card to card and scrolls the page along, and a faint
// neon border shows which card is in view. Other platforms are unchanged.

import SwiftUI

/// Lets Apple TV focus rest on a read-only card.
struct TVScrollStop: ViewModifier {
    #if os(tvOS)
    @FocusState private var isFocused: Bool
    #endif

    func body(content: Content) -> some View {
        #if os(tvOS)
        content
            .focusable()
            .focused($isFocused)
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                        lineWidth: isFocused ? 3 : 0
                    )
            }
            .animation(.easeOut(duration: 0.2), value: isFocused)
        #else
        content
        #endif
    }
}

extension View {
    /// Makes this card a focus stop on Apple TV, so the remote can scroll to it.
    func tvScrollStop() -> some View {
        modifier(TVScrollStop())
    }
}
