// StartScreenTip.swift
//
// Hands the start screen's current onboarding tip down to the card it points
// at, through the environment, so the layouts in between don't need to pass it.

import SwiftUI
import TipKit

/// The tip the start screen shows right now, and what its buttons do.
struct StartScreenTip {
    /// The tip to show, or `nil` when there is none.
    var tip: (any Tip)?
    /// Runs when the player presses one of the tip's buttons.
    var onAction: @MainActor @Sendable (Tips.Action) -> Void = { _ in }
}

extension EnvironmentValues {
    /// The start screen's current onboarding tip.
    @Entry var startScreenTip = StartScreenTip()
}
