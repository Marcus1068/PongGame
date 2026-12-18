// GamepadHighlightRing.swift
//
// White outline with a soft glow around the item a controller has selected,
// matching the focus look of the winner screen buttons.

import SwiftUI

/// Draws the selection ring in the requested shape.
struct GamepadHighlightRing: View {
    let ring: GamepadRing

    var body: some View {
        Group {
            switch ring {
            case .none:
                EmptyView()
            case .capsule:
                Capsule().strokeBorder(.white, lineWidth: 3)
            case .circle:
                Circle().strokeBorder(.white, lineWidth: 3)
            case .roundedRectangle(let cornerRadius):
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(.white, lineWidth: 3)
            }
        }
        .shadow(color: .white.opacity(0.45), radius: 12)
        .allowsHitTesting(false)
    }
}
