// GamepadEnvironment.swift
//
// Environment values that carry a screen's controller selection down to the
// buttons and rows that draw it.

import SwiftUI

extension EnvironmentValues {
    /// The item a screen's controller selection is on, if any.
    @Entry var gamepadSelection: AnyHashable?
    /// Whether this view is the selected item. Set by `gamepadTarget(_:ring:)`
    /// for views that draw their own highlight, such as the mode cards.
    @Entry var isGamepadHighlighted = false
    /// Whether screens may act on controller commands. Off for the screens
    /// behind a sheet, so only the sheet in front responds.
    @Entry var gamepadEventsEnabled = true
}
