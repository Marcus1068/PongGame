// FreeMovementTip.swift
//
// Start-screen tip that offers free paddle movement to players who haven't
// switched it on.

import SwiftUI
import TipKit

/// Suggests free movement and switches it on with one press.
struct FreeMovementTip: Tip {
    /// Mirrors the setting, so the tip only shows while it is off.
    @Parameter static var isFreeMovementOn: Bool = false

    /// The tip's button that turns free movement on.
    static let enableActionID = "enableFreeMovement"

    var title: Text {
        Text(.tipFreeMovementTitle)
    }

    var message: Text? {
        Text(.tipFreeMovementMessage)
    }

    var image: Image? {
        Image(systemName: "arrow.left.and.right")
    }

    var actions: [Action] {
        Action(id: Self.enableActionID) {
            Text(.tipFreeMovementAction)
        }
    }

    var rules: [Rule] {
        #Rule(Self.$isFreeMovementOn) { $0 == false }
        #Rule(OnboardingTipRules.matchFinished) { $0.donations.count >= 2 }
    }

    var options: [any TipOption] {
        MaxDisplayCount(OnboardingTipRules.maxDisplayCount)
    }
}
