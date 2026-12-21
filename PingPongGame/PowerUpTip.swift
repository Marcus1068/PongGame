// PowerUpTip.swift
//
// Start-screen tip that explains how power-ups are collected.

import SwiftUI
import TipKit

/// Explains that the ball collects a power-up for whoever hit it last.
struct PowerUpTip: Tip {
    /// Mirrors the settings, so the tip only shows while power-ups are on.
    @Parameter static var arePowerUpsOn: Bool = true

    var title: Text {
        Text(.tipPowerUpsTitle)
    }

    var message: Text? {
        Text(.tipPowerUpsMessage)
    }

    var image: Image? {
        Image(systemName: "sparkles")
    }

    var rules: [Rule] {
        #Rule(Self.$arePowerUpsOn) { $0 == true }
        #Rule(OnboardingTipRules.matchFinished) { $0.donations.count >= 1 }
    }

    var options: [any TipOption] {
        MaxDisplayCount(OnboardingTipRules.maxDisplayCount)
    }
}
