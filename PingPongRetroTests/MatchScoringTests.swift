//
//  MatchScoringTests.swift
//  PingPongRetroTests
//
//  Tests for the end score, the two-point lead and match points.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct MatchScoringTests {
    private let plain = MatchScoring(target: 5, requiresTwoPointLead: false)
    private let byTwo = MatchScoring(target: 5, requiresTwoPointLead: true)

    // MARK: - Rules

    @Test func reachingTheTargetWinsWithoutTheLeadRule() {
        #expect(plain.winner(playerScore: 5, opponentScore: 4) == .playerOne)
        #expect(plain.winner(playerScore: 3, opponentScore: 5) == .playerTwo)
        #expect(plain.winner(playerScore: 4, opponentScore: 4) == nil)
    }

    @Test func aOnePointLeadIsNotEnoughWithTheLeadRule() {
        #expect(byTwo.winner(playerScore: 5, opponentScore: 4) == nil)
        #expect(byTwo.winner(playerScore: 6, opponentScore: 4) == .playerOne)
        #expect(byTwo.winner(playerScore: 9, opponentScore: 11) == .playerTwo)
        #expect(byTwo.winner(playerScore: 5, opponentScore: 3) == .playerOne)
    }

    @Test func matchPointsFollowTheRules() {
        #expect(plain.matchPointSides(playerScore: 4, opponentScore: 2) == [.playerOne])
        #expect(plain.matchPointSides(playerScore: 4, opponentScore: 4) == [.playerOne, .playerTwo])
        #expect(plain.matchPointSides(playerScore: 2, opponentScore: 3).isEmpty)
        // Level near the target, nobody can win with one point.
        #expect(byTwo.matchPointSides(playerScore: 4, opponentScore: 4).isEmpty)
        #expect(byTwo.matchPointSides(playerScore: 7, opponentScore: 8) == [.playerTwo])
    }

    @Test func suddenDeathGivesBothSidesAMatchPoint() {
        let sides = byTwo.matchPointSides(playerScore: 1, opponentScore: 1, isSuddenDeath: true)
        #expect(sides == [.playerOne, .playerTwo])
    }

    // MARK: - Game state

    @Test func aMatchWithTheLeadRuleGoesOnPastTheEndScore() {
        let state = TestStates.match(maxScore: 5)
        state.isWinByTwoEnabled = true
        for _ in 0 ..< 4 {
            state.registerPoint(for: .playerOne)
            state.registerPoint(for: .playerTwo)
        }
        state.registerPoint(for: .playerOne)
        #expect(state.gamePhase == .playing)
        #expect(state.matchPointSides == [.playerOne])
        state.registerPoint(for: .playerOne)
        #expect(state.gamePhase == .winner(.playerOne))
    }

    @Test func aMatchPointIsShownAndAnnounced() throws {
        let state = TestStates.match(maxScore: 3)
        state.registerPoint(for: .playerTwo)
        #expect(state.latestHighlightText != String(localized: .matchPointHighlight))
        state.registerPoint(for: .playerTwo)
        #expect(state.latestHighlightText == String(localized: .matchPointHighlight))
        let announcement = try #require(state.announcement)
        #expect(announcement.text.hasSuffix(String(localized: .matchPointHighlight)))
    }

    @Test func endlessRunsHaveNoMatchPoint() {
        let state = TestStates.match(mode: .endless)
        #expect(state.matchPointSides.isEmpty)
    }

    @Test func theLeadRuleIsSavedAndSynced() throws {
        let decoded = try JSONDecoder().decode(GamePreferences.self, from: Data("{}".utf8))
        #expect(!decoded.winByTwoEnabled)
        let state = TestStates.match()
        state.applyCloudChange(preferences: GamePreferences(winByTwoEnabled: true), progress: nil)
        #expect(state.isWinByTwoEnabled)
    }
}
