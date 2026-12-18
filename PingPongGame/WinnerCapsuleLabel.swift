// WinnerCapsuleLabel.swift
//
// The capsule-shaped label of a winner screen button.

import SwiftUI

/// Draws a winner button's label on a gradient capsule. On Apple TV the
/// focused capsule gets a white outline and glow, since the remote has no
/// pointer to show which button it will select.
struct WinnerCapsuleLabel<Label: View>: View {
    let label: Label
    let colors: [Color]
    let foreground: Color

    @Environment(\.isFocused) private var isFocused
    @Environment(\.isGamepadHighlighted) private var isGamepadHighlighted

    var body: some View {
        label
            .font(.headline)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(foreground)
            .padding(.horizontal, 26)
            .padding(.vertical, 14)
            .background(
                LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing),
                in: Capsule()
            )
            .overlay {
                Capsule()
                    .strokeBorder(.white, lineWidth: 3)
                    .opacity(isHighlighted ? 1 : 0)
            }
            .shadow(color: .white.opacity(isHighlighted ? 0.45 : 0), radius: 16)
            .animation(.easeOut(duration: 0.2), value: isHighlighted)
    }

    /// Whether to draw the focus look: for Apple TV focus, and for the Mac's
    /// controller selection. iPad and Mac keep their own keyboard focus ring.
    private var isHighlighted: Bool {
        #if os(tvOS)
        isFocused || isGamepadHighlighted
        #else
        isGamepadHighlighted
        #endif
    }
}
