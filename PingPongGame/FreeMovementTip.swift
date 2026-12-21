// FreeMovementTip.swift
//
// Start-screen tip that offers free paddle movement to players who haven't
// switched it on.

import SwiftUI
import TipKit

/// Suggests free movement and, except on Apple TV, switches it on with one press.
struct FreeMovementTip: Tip {
    /// Mirrors the setting, so the tip only shows while it is off.
    @Parameter static var isFreeMovementOn: Bool = false

    /// The tip's button that turns free movement on.
    static let enableActionID = "enableFreeMovement"

    var title: Text {
        Text(.tipFreeMovementTitle)
    }

    var message: Text? {
        #if os(tvOS)
        // The remote can't reach a button in a tip, so point to the setting.
        Text(.tipFreeMovementMessageTV)
        #else
        Text(.tipFreeMovementMessage)
        #endif
    }

    var image: Image? {
        Image(systemName: "arrow.left.and.right")
    }

    #if !os(tvOS)
    var actions: [Action] {
        Action(id: Self.enableActionID) {
            Text(.tipFreeMovementAction)
        }
    }
    #endif

    var rules: [Rule] {
        #Rule(Self.$isFreeMovementOn) { $0 == false }
        #Rule(OnboardingTipRules.matchFinished) { $0.donations.count >= 2 }
    }

    var options: [any TipOption] {
        MaxDisplayCount(OnboardingTipRules.maxDisplayCount)
    }
}
