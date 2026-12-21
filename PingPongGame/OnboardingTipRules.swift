// OnboardingTipRules.swift
//
// Shared values for the onboarding tips' rules. TipKit evaluates rules off
// the main actor, so these live outside it.

import TipKit

/// Values the onboarding tips' rules and options share.
nonisolated enum OnboardingTipRules {
    /// Donated after every finished match or Endless run. Tips wait for it,
    /// so a new player first plays before being taught anything.
    static let matchFinished = Tips.Event(id: "matchFinished")

    /// How often a tip appears before it stops on its own.
    static let maxDisplayCount = 3
}
