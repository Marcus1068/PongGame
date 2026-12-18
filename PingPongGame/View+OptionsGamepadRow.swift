// View+OptionsGamepadRow.swift
//
// Marks a Settings row as selectable with a controller.

import SwiftUI

extension View {
    /// Outlines this row while the controller selection is on `item`.
    func optionsGamepadRow(_ item: OptionsGamepadItem) -> some View {
        gamepadTarget(item, ring: .roundedRectangle(cornerRadius: 12), ringOutset: 8)
    }
}
