//
//  HighlightMessageTests.swift
//  PingPongRetroTests
//
//  Unit tests for the footer status messages in `GameState`: event messages
//  clear themselves after some live play, while state messages stay put.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct HighlightMessageTests {
    /// A one-player match backed by an isolated `UserDefaults` suite.
    private func makeMatch(duration: MatchDuration = .scoreOnly) -> GameState {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let state = GameState(defaults: defaults, syncsToCloud: false)
        state.matchDuration = duration
        state.startMatch(mode: .onePlayer)
        return state
    }

    @Test func eventMessagesClearAfterTheirPlayTime() {
        let state = makeMatch()
        state.registerPowerUpCollected(.slowMotion, collectedBy: .playerOne)
        #expect(state.latestHighlightText != nil)

        state.advanceHighlightTimer(by: GameConfig.highlightDuration - 0.5)
        #expect(state.latestHighlightText != nil)

        state.advanceHighlightTimer(by: 1)
        #expect(state.latestHighlightText == nil)
    }

    @Test func newerMessageRestartsTheCountdown() {
        let state = makeMatch()
        state.showHighlight("First")
        state.advanceHighlightTimer(by: GameConfig.highlightDuration - 0.5)

        state.showHighlight("Second")
        state.advanceHighlightTimer(by: 1)

        #expect(state.latestHighlightText == "Second")
    }

    @Test func overtimeMessageOutlivesAnEarlierEventCountdown() {
        let state = makeMatch(duration: .oneMinute)
        state.showHighlight("Speed boost")

        state.updateRemainingMatchTime(elapsed: 60)
        state.advanceHighlightTimer(by: GameConfig.highlightDuration * 4)

        #expect(state.currentMatchStats.reachedOvertime)
        #expect(state.latestHighlightText == String(localized: "Overtime: next point wins"))
    }

    @Test func startingOrLeavingAMatchClearsTheMessage() {
        let state = makeMatch()
        state.showHighlight("Sticky", duration: nil)
        state.resetToMenu()
        #expect(state.latestHighlightText == nil)

        state.showHighlight("Sticky", duration: nil)
        state.startMatch(mode: .onePlayer)
        #expect(state.latestHighlightText == nil)
    }
}
