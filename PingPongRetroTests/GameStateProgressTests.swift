//
//  GameStateProgressTests.swift
//  PingPongRetroTests
//
//  Unit tests for lifetime statistics and achievements recorded when a match ends.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct GameStateProgressTests {
    @Test func winningAgainstTheComputerRecordsWinAndAchievement() {
        let state = TestStates.match(maxScore: 1)
        state.registerPoint(for: .playerOne)

        #expect(state.lifetimeStats.gamesPlayed == 1)
        #expect(state.lifetimeStats.wins == 1)
        #expect(state.lifetimeStats.losses == 0)
        #expect(state.achievements.contains(.firstVictory))
    }

    @Test func losingAgainstTheComputerRecordsLoss() {
        let state = TestStates.match(maxScore: 1)
        state.registerPoint(for: .playerTwo)

        #expect(state.lifetimeStats.wins == 0)
        #expect(state.lifetimeStats.losses == 1)
        #expect(!state.achievements.contains(.firstVictory))
    }

    @Test func localMultiplayerDoesNotCountWinsLossesOrVictoryAchievements() {
        let state = TestStates.match(mode: .twoPlayers, maxScore: 1)
        state.registerPoint(for: .playerOne)
        state.startMatch(mode: .twoPlayers)
        state.registerPoint(for: .playerTwo)

        #expect(state.lifetimeStats.gamesPlayed == 2)
        #expect(state.lifetimeStats.wins == 0)
        #expect(state.lifetimeStats.losses == 0)
        #expect(!state.achievements.contains(.firstVictory))
        #expect(!state.achievements.contains(.tactician))
    }

    @Test func tacticianRequiresNoBoostsAndNoPowerUps() {
        let (plain, _) = TestStates.state()
        plain.maxScore = 1
        plain.isSpeedBoostEnabled = false
        plain.enabledPowerUps = []
        plain.startMatch(mode: .onePlayer)
        plain.registerPoint(for: .playerOne)
        #expect(plain.achievements.contains(.tactician))

        let (boosted, _) = TestStates.state()
        boosted.maxScore = 1
        boosted.isSpeedBoostEnabled = true
        boosted.enabledPowerUps = []
        boosted.startMatch(mode: .onePlayer)
        boosted.registerPoint(for: .playerOne)
        #expect(!boosted.achievements.contains(.tactician))
    }

    @Test func rallySpeedAndOvertimeAchievementsUnlockAtTheirThresholds() {
        let below = TestStates.match(maxScore: 1)
        below.registerRallyLength(11)
        below.registerSpeedBoost()
        below.registerSpeedBoost()
        below.registerPoint(for: .playerOne)
        #expect(!below.achievements.contains(.longRally))
        #expect(!below.achievements.contains(.speedJunkie))

        let reached = TestStates.match(maxScore: 1)
        reached.registerRallyLength(12)
        (0..<3).forEach { _ in reached.registerSpeedBoost() }
        reached.registerPoint(for: .playerOne)
        #expect(reached.achievements.contains(.longRally))
        #expect(reached.achievements.contains(.speedJunkie))

        let overtime = TestStates.match(maxScore: 10, duration: .oneMinute)
        overtime.updateRemainingMatchTime(elapsed: 60)
        overtime.registerPoint(for: .playerOne)
        #expect(overtime.achievements.contains(.marathon))
    }

    @Test func collectorUnlocksAfterEveryPowerUpTypeInOneMatch() {
        let state = TestStates.match()
        for powerUp in PowerUpType.allCases.dropLast() {
            state.registerPowerUpCollected(powerUp, collectedBy: .playerOne)
        }
        #expect(!state.achievements.contains(.collector))

        state.registerPowerUpCollected(PowerUpType.allCases.last!, collectedBy: .playerOne)
        #expect(state.achievements.contains(.collector))
    }

    @Test func lifetimeTotalsAccumulateAcrossMatches() {
        let state = TestStates.match(maxScore: 1)
        state.registerHit()
        state.registerHit()
        state.registerRallyLength(7)
        state.registerPoint(for: .playerOne)

        state.startMatch(mode: .onePlayer)
        state.registerHit()
        state.registerRallyLength(3)
        state.registerPoint(for: .playerTwo)

        #expect(state.lifetimeStats.totalHits == 3)
        #expect(state.lifetimeStats.longestRally == 7)
        #expect(state.lifetimeStats.gamesPlayed == 2)
    }

    @Test func favoriteModeIsTheMostPlayedMode() {
        let state = TestStates.match(maxScore: 1)
        #expect(state.lifetimeStats.favoriteMode == .onePlayer)

        for _ in 0..<2 {
            state.startMatch(mode: .twoPlayers)
            state.registerPoint(for: .playerOne)
        }
        state.startMatch(mode: .onePlayer)
        state.registerPoint(for: .playerOne)

        #expect(state.lifetimeStats.favoriteMode == .twoPlayers)

        state.startMatch(mode: .onePlayer)
        state.registerPoint(for: .playerOne)
        state.startMatch(mode: .onePlayer)
        state.registerPoint(for: .playerOne)

        #expect(state.lifetimeStats.favoriteMode == .onePlayer)
    }
}
