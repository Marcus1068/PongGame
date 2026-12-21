// OnboardingEventReporting.swift
//
// Something that learns what the player has already discovered, so the
// start screen's tips can stop explaining it.

import Foundation

/// Receives the game events that the onboarding tips care about.
protocol OnboardingEventReporting: AnyObject {
    /// A match or Endless run just ended.
    func matchDidFinish()
    /// The player returned the ball with a lot of spin.
    func playerDidMakeSpinShot()
    /// The player collected a power-up.
    func playerDidCollectPowerUp()
}
