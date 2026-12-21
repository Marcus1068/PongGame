// SpinTip.swift
//
// Start-screen tip that explains spin, once the player has finished a match.

import SwiftUI
import TipKit

/// Explains that moving the paddle while hitting curves the ball.
struct SpinTip: Tip {
    var title: Text {
        Text(.tipSpinTitle)
    }

    var message: Text? {
        Text(.tipSpinMessage)
    }

    var image: Image? {
        Image(systemName: "arrow.up.right.circle")
    }

    var rules: [Rule] {
        // Wait until the player knows the basics from one match.
        #Rule(OnboardingTipRules.matchFinished) { $0.donations.count >= 1 }
    }

    var options: [any TipOption] {
        MaxDisplayCount(OnboardingTipRules.maxDisplayCount)
    }
}
