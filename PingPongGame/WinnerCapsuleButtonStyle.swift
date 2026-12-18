// WinnerCapsuleButtonStyle.swift
//
// Capsule button style used on the winner screen.

import SwiftUI

/// Shared capsule button styling for the winner actions so primary and secondary
/// buttons keep the same shape and spacing.
struct WinnerCapsuleButtonStyle: PrimitiveButtonStyle {
    let colors: [Color]
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        Button(action: configuration.trigger) {
            configuration.label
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
        }
        .buttonStyle(.plain)
    }
}
