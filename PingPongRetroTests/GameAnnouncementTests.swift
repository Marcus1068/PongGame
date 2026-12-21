//
//  GameAnnouncementTests.swift
//  PingPongRetroTests
//
//  VoiceOver messages for points, overtime and the end of a match.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct GameAnnouncementTests {
    @Test func pointAnnouncesTheScorerAndTheNewScore() throws {
        let state = TestStates.match(maxScore: 5)
        state.registerPoint(for: .playerTwo)

        let text = try #require(state.announcement?.text)
        #expect(text.contains(GameMode.onePlayer.displayName(for: .playerTwo)))
        #expect(text.hasSuffix(state.spokenScore))
        #expect(state.spokenScore.contains("1"))
    }

    @Test func everyPointMakesANewAnnouncement() throws {
        let state = TestStates.match(maxScore: 5)
        state.registerPoint(for: .playerOne)
        let first = try #require(state.announcement)
        state.registerPoint(for: .playerOne)
        let second = try #require(state.announcement)

        #expect(first.id != second.id)
        #expect(first.text != second.text)
    }

    @Test func winningPointAnnouncesTheWinnerInsteadOfThePoint() throws {
        let state = TestStates.match(maxScore: 1)
        state.registerPoint(for: .playerOne)

        let text = try #require(state.announcement?.text)
        let wins = String(localized: "\(GameMode.onePlayer.displayName(for: .playerOne)) Wins!")
        #expect(text.hasPrefix(wins))
        #expect(text.hasSuffix(state.spokenScore))
    }

    @Test func suddenDeathIsAnnounced() {
        let state = TestStates.match(maxScore: 10, duration: .oneMinute)
        state.updateRemainingMatchTime(elapsed: 60)

        #expect(state.announcement?.text == String(localized: "Overtime: next point wins"))
    }

    @Test func twoPlayerMatchesNameThePlayers() throws {
        let state = TestStates.match(maxScore: 5)
        state.startMatch(mode: .twoPlayers)
        state.registerPoint(for: .playerOne)

        let text = try #require(state.announcement?.text)
        #expect(text.contains(GameMode.twoPlayers.displayName(for: .playerOne)))
    }
}
