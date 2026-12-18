// TVOptionsRowButtonStyle.swift
//
// Button style of the Apple TV settings rows. A custom style keeps tvOS from
// drawing its white focus platter, which would hide the row's white text; the
// row draws its own focus look instead.

#if os(tvOS)
import SwiftUI

/// Leaves the focus look to the row and dims it slightly while pressed.
struct TVOptionsRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
#endif
