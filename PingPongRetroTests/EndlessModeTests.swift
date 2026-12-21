//
//  EndlessModeTests.swift
//  PingPongRetroTests
//
//  The Endless practice mode: counting returns, ending a run, the record,
//  and keeping runs out of the synced match history.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct EndlessModeTests {
    @Test func endlessRunHasNoClock() {
        let state = TestStates.match(mode: .endless, duration: .oneMinute)
        #expect(state.remainingMatchTime == nil)
        #expect(state.formattedTimer == nil)
    }

    @Test func returnsOnlyCountInEndless() {
        let match = TestStates.match(mode: .onePlayer)
        match.registerEndlessReturn()
        #expect(match.playerScore == 0)

        let run = TestStates.match(mode: .endless)
        run.registerEndlessReturn()
        run.registerEndlessReturn()
        #expect(run.playerScore == 2)
    }

    @Test func missEndsTheRunWithANewRecord() throws {
        let state = TestStates.match(mode: .endless)
        for _ in 0..<3 { state.registerEndlessReturn() }

        state.registerPoint(for: .playerTwo)

        #expect(state.gamePhase.isWinner)
        let run = try #require(state.lastEndlessRun)
        #expect(run == EndlessRunResult(returns: 3, previousBest: 0))
        #expect(run.isNewRecord)
        #expect(state.lifetimeStats.bestEndlessRun == 3)
        #expect(state.announcement?.text.contains("3") == true)
    }

    @Test func shorterRunKeepsTheRecord() throws {
        let state = TestStates.match(mode: .endless)
        state.lifetimeStats.bestEndlessRun = 10
        for _ in 0..<4 { state.registerEndlessReturn() }

        state.registerPoint(for: .playerTwo)

        let run = try #require(state.lastEndlessRun)
        #expect(!run.isNewRecord)
        #expect(state.lifetimeStats.bestEndlessRun == 10)
    }

    @Test func endlessRunsStayOutOfTheMatchHistory() {
        let state = TestStates.match(mode: .endless)
        state.registerEndlessReturn()
        state.registerPoint(for: .playerTwo)

        #expect(state.leaderboard.isEmpty)
        #expect(state.lifetimeStats.wins == 0)
        #expect(state.lifetimeStats.losses == 0)
        #expect(state.lifetimeStats.gamesPlayed == 1)
        #expect(state.lifetimeStats.favoriteMode == .onePlayer)
    }

    @Test func scoreCardsShowTheRecordAndTheReturns() {
        let state = TestStates.match(mode: .endless)
        state.lifetimeStats.bestEndlessRun = 10
        for _ in 0..<3 { state.registerEndlessReturn() }

        #expect(state.leadingScoreTitle == String(localized: .endlessBestTitle))
        #expect(state.trailingScoreTitle == String(localized: .endlessReturnsTitle))
        #expect(state.leadingScore == 10)

        for _ in 0..<9 { state.registerEndlessReturn() }
        // The running count takes over the record card once it passes it.
        #expect(state.leadingScore == 12)
    }

    @Test func matchesStillShowBothPlayers() {
        let state = TestStates.match(mode: .onePlayer)
        state.registerPoint(for: .playerTwo)
        #expect(state.leadingScoreTitle == state.opponentDisplayName)
        #expect(state.leadingScore == 1)
        #expect(state.trailingScoreTitle == state.playerDisplayName)
    }

    @Test func playAgainStartsAnotherRunRightAway() {
        let state = TestStates.match(mode: .endless)
        state.registerEndlessReturn()
        state.registerPoint(for: .playerTwo)

        state.playAgain()

        #expect(state.gamePhase == .playing)
        #expect(state.gameMode == .endless)
        #expect(state.playerScore == 0)
        #expect(state.lastEndlessRun == nil)
    }

    @Test func playAgainAfterAMatchReturnsToTheMenu() {
        let state = TestStates.match(mode: .onePlayer, maxScore: 1)
        state.registerPoint(for: .playerOne)

        state.playAgain()

        #expect(state.gamePhase == .modeSelection)
    }

    @Test func syncedCopiesKeepTheBestRun() {
        var local = LifetimeStatistics()
        local.bestEndlessRun = 7
        var cloud = LifetimeStatistics()
        cloud.bestEndlessRun = 12

        #expect(local.merged(with: cloud).bestEndlessRun == 12)
        #expect(cloud.merged(with: local).bestEndlessRun == 12)
    }

    @Test func savesWithoutTheRecordStillLoad() throws {
        let olderSave = Data(#"{"gamesPlayed":4,"wins":2}"#.utf8)
        let stats = try JSONDecoder().decode(LifetimeStatistics.self, from: olderSave)
        #expect(stats.gamesPlayed == 4)
        #expect(stats.bestEndlessRun == 0)
    }

    @Test func savedProgressReachesTheReporter() throws {
        let state = TestStates.match(mode: .endless)
        let reporter = ProgressSpy()
        state.progressReporter = reporter
        for _ in 0..<5 { state.registerEndlessReturn() }

        state.registerPoint(for: .playerTwo)

        let progress = try #require(reporter.reports.last)
        #expect(progress.lifetimeStats.bestEndlessRun == 5)
    }
}

/// Records every progress report.
@MainActor
private final class ProgressSpy: PlayerProgressReporting {
    private(set) var reports: [PlayerProgress] = []

    func report(_ progress: PlayerProgress) {
        reports.append(progress)
    }
}
