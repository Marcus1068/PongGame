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
            WinnerCapsuleLabel(label: configuration.label, colors: colors, foreground: foreground)
        }
        #if os(tvOS)
        // The plain style would put the system's rectangular focus platter
        // around the capsule; the label draws its own focus look instead.
        .buttonStyle(PressScaleButtonStyle())
        #else
        .buttonStyle(.plain)
        #endif
    }
}
