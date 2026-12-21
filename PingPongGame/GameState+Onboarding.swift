// GameState+Onboarding.swift
//
// Passes the moments the onboarding tips listen for on to the app.

import Foundation

extension GameState {
    /// Called by the scene when a person, not the computer, returns the ball
    /// with a lot of spin.
    func registerSpinShot() {
        onboardingReporter?.playerDidMakeSpinShot()
    }
}
