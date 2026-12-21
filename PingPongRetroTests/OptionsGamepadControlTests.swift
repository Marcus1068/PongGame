// OptionsGamepadControlTests.swift
//
// Checks how a controller changes the settings on the Settings screen.

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct OptionsGamepadControlTests {
    private func makeState() -> GameState {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return GameState(defaults: defaults, syncsToCloud: false)
    }

    @Test func volumeRowIsOnlyOfferedWithSoundOn() {
        let state = makeState()
        state.isSoundEnabled = true
        #expect(OptionsGamepadControl.items(for: state).contains(.volume))
        state.isSoundEnabled = false
        #expect(!OptionsGamepadControl.items(for: state).contains(.volume))
        #expect(OptionsGamepadControl.items(for: state).contains(.sound))
    }

    @Test func leftAndRightStepThroughChoicesAndStopAtTheEnds() {
        let state = makeState()
        state.maxScore = 5
        OptionsGamepadControl.adjust(.endScore, by: 1, in: state)
        #expect(state.maxScore == 7)
        state.maxScore = 21
        OptionsGamepadControl.adjust(.endScore, by: 1, in: state)
        #expect(state.maxScore == 21)
    }

    @Test func aMovesAChoiceOnAndWrapsAround() {
        let state = makeState()
        state.difficulty = Difficulty.allCases.last ?? .hard
        OptionsGamepadControl.activate(.difficulty, in: state)
        #expect(state.difficulty == Difficulty.allCases.first)
    }

    @Test func switchesTurnOffToTheLeftOnToTheRightAndFlipWithA() {
        let state = makeState()
        state.isSpeedBoostEnabled = true
        OptionsGamepadControl.adjust(.speedBoosts, by: -1, in: state)
        #expect(!state.isSpeedBoostEnabled)
        OptionsGamepadControl.adjust(.speedBoosts, by: 1, in: state)
        #expect(state.isSpeedBoostEnabled)
        OptionsGamepadControl.activate(.speedBoosts, in: state)
        #expect(!state.isSpeedBoostEnabled)
    }

    @Test func powerUpsAreSwitchedOneByOne() {
        let state = makeState()
        state.enabledPowerUps = Set(PowerUpType.allCases)
        OptionsGamepadControl.activate(.powerUp(.curveShot), in: state)
        #expect(state.enabledPowerUps == [.paddleExpand, .slowMotion])
    }

    @Test func slidersMoveInStepsWithinTheirRange() {
        let state = makeState()
        state.ballSpeed = 1.0
        OptionsGamepadControl.adjust(.ballSpeed, by: 1, in: state)
        #expect(abs(state.ballSpeed - 1.1) < 0.0001)
        state.soundVolume = 0.0
        OptionsGamepadControl.adjust(.volume, by: -1, in: state)
        #expect(state.soundVolume == 0)
    }
}
