//
//  CloudSyncTests.swift
//  PingPongRetroTests
//
//  Unit tests for applying settings and progress that iCloud delivers from
//  another device: settings are replaced, progress is merged.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct CloudSyncTests {
    private func makeState(suite: String = UUID().uuidString) -> (state: GameState, defaults: UserDefaults) {
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (GameState(defaults: defaults, syncsToCloud: false), defaults)
    }

    private func entry(daysAgo: Double, score: String = "5-3") -> LeaderboardEntry {
        LeaderboardEntry(
            date: Date.now.addingTimeInterval(-daysAgo * 86_400),
            mode: .onePlayer,
            winner: .playerOne,
            scoreLine: score,
            longestRally: 4,
            speedBoosts: 1
        )
    }

    // MARK: - Merging

    @Test func lifetimeTotalsKeepTheHigherValueOfEachField() {
        var local = LifetimeStatistics()
        local.gamesPlayed = 10
        local.wins = 7
        local.gamesPlayedByMode = ["onePlayer": 8, "twoPlayers": 2]
        var remote = LifetimeStatistics()
        remote.gamesPlayed = 12
        remote.wins = 6
        remote.longestRally = 20
        remote.gamesPlayedByMode = ["onePlayer": 12]

        let merged = local.merged(with: remote)

        #expect(merged.gamesPlayed == 12)
        #expect(merged.wins == 7)
        #expect(merged.longestRally == 20)
        #expect(merged.gamesPlayedByMode == ["onePlayer": 12, "twoPlayers": 2])
    }

    @Test func progressMergeUnitesAchievementsAndMatches() {
        let shared = entry(daysAgo: 3)
        let onlyLocal = entry(daysAgo: 1)
        let onlyRemote = entry(daysAgo: 2)
        let local = PlayerProgress(leaderboard: [onlyLocal, shared], achievements: [.firstVictory])
        let remote = PlayerProgress(leaderboard: [onlyRemote, shared], achievements: [.rallyMaster])

        let merged = local.merged(with: remote)

        #expect(merged.achievements == [.firstVictory, .rallyMaster])
        #expect(merged.leaderboard.map(\.id) == [onlyLocal.id, onlyRemote.id, shared.id])
    }

    @Test func mergedLeaderboardKeepsOnlyTheNewestMatches() {
        let local = PlayerProgress(leaderboard: (0 ..< 8).map { entry(daysAgo: Double($0) * 2) })
        let remote = PlayerProgress(leaderboard: (0 ..< 8).map { entry(daysAgo: Double($0) * 2 + 1) })

        let merged = local.merged(with: remote)

        #expect(merged.leaderboard.count == GameConfig.leaderboardLimit)
        let dates = merged.leaderboard.map(\.date)
        #expect(dates == dates.sorted(by: >))
    }

    // MARK: - Applying a change

    @Test func incomingSettingsReplaceLocalOnesAndAreSavedLocally() async throws {
        let suite = UUID().uuidString
        let (state, _) = makeState(suite: suite)
        let remote = GamePreferences(visualTheme: .amberMonitor, difficulty: .hard, maxScore: 11)

        state.applyCloudChange(preferences: remote, progress: nil)

        #expect(state.visualTheme == .amberMonitor)
        #expect(state.difficulty == .hard)
        #expect(state.maxScore == 11)
        // Wait past the save debounce to be sure nothing overwrites the copy.
        try await Task.sleep(for: .milliseconds(500))
        let (reloaded, _) = makeStateKeeping(suite: suite)
        #expect(reloaded.visualTheme == .amberMonitor)
        #expect(reloaded.maxScore == 11)
    }

    @Test func incomingProgressIsMergedIntoTheLocalProgress() throws {
        let (state, _) = makeState()
        state.maxScore = 1
        state.startMatch(mode: .onePlayer)
        state.registerPoint(for: .playerOne)
        let localMatch = try #require(state.leaderboard.first)

        var remoteStats = LifetimeStatistics()
        remoteStats.gamesPlayed = 5
        let remoteMatch = entry(daysAgo: 1)
        state.applyCloudChange(
            preferences: nil,
            progress: PlayerProgress(lifetimeStats: remoteStats, leaderboard: [remoteMatch], achievements: [.marathon])
        )

        #expect(state.lifetimeStats.gamesPlayed == 5)
        #expect(state.lifetimeStats.wins == 1)
        #expect(state.achievements.isSuperset(of: [.firstVictory, .marathon]))
        #expect(state.leaderboard.map(\.id) == [localMatch.id, remoteMatch.id])
    }

    /// Opens a second state on an existing suite without clearing it first.
    private func makeStateKeeping(suite: String) -> (state: GameState, defaults: UserDefaults) {
        let defaults = UserDefaults(suiteName: suite)!
        return (GameState(defaults: defaults, syncsToCloud: false), defaults)
    }
}
