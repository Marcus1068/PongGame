//
//  OnboardingEventTests.swift
//  PingPongRetroTests
//
//  Tests that the game tells the onboarding tips what the player did.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct OnboardingEventTests {
    @Test func aFinishedMatchIsReported() {
        let state = TestStates.match(mode: .onePlayer, maxScore: 3)
        let onboarding = RecordingOnboarding()
        state.onboardingReporter = onboarding
        for _ in 0 ..< 3 {
            state.registerPoint(for: .playerOne)
        }
        #expect(state.gamePhase == .winner(.playerOne))
        #expect(onboarding.finishedMatches == 1)
    }

    @Test func onlyThePlayersPowerUpsAreReported() {
        let state = TestStates.match()
        let onboarding = RecordingOnboarding()
        state.onboardingReporter = onboarding
        state.registerPowerUpCollected(.slowMotion, collectedBy: .playerTwo)
        #expect(onboarding.collectedPowerUps == 0)
        state.registerPowerUpCollected(.slowMotion, collectedBy: .playerOne)
        #expect(onboarding.collectedPowerUps == 1)
    }

    @Test func aSpinShotIsReported() {
        let state = TestStates.match()
        let onboarding = RecordingOnboarding()
        state.onboardingReporter = onboarding
        state.registerSpinShot()
        #expect(onboarding.spinShots == 1)
    }
}
