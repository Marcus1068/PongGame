// OnboardingTips.swift
//
// Sets up TipKit for the start screen's tips and turns game events into tip
// progress: a tip goes away for good once the player has done what it
// explains, or after it has been shown a few times.

import TipKit

/// Connects the game to the onboarding tips.
final class OnboardingTips: OnboardingEventReporting {
    /// Loads the tips' saved state. Call once when the app starts.
    static func configure() {
        try? Tips.configure([.displayFrequency(.immediate)])
    }

    /// Keeps the tips' rules in step with the settings.
    static func update(isFreeMovementOn: Bool, arePowerUpsOn: Bool) {
        FreeMovementTip.isFreeMovementOn = isFreeMovementOn
        PowerUpTip.arePowerUpsOn = arePowerUpsOn
    }

    func matchDidFinish() {
        Task {
            await OnboardingTipRules.matchFinished.donate()
        }
    }

    func playerDidMakeSpinShot() {
        SpinTip().invalidate(reason: .actionPerformed)
    }

    func playerDidCollectPowerUp() {
        PowerUpTip().invalidate(reason: .actionPerformed)
    }
}
