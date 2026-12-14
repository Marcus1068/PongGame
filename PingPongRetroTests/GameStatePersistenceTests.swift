//
//  GameStatePersistenceTests.swift
//  PingPongRetroTests
//
//  Unit tests for saving and loading preferences and progress in `GameState`,
//  including data written by older app versions.
//

import Foundation
import Testing
@testable import PingPongRetro

@MainActor
struct GameStatePersistenceTests {
    /// Creates a state backed by an isolated `UserDefaults` suite and no iCloud sync,
    /// so tests never touch the developer's real settings or progress.
    private func makeState(suite: String) -> (state: GameState, defaults: UserDefaults) {
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (GameState(defaults: defaults, syncsToCloud: false), defaults)
    }

    @Test func progressSurvivesRecreatingTheState() {
        let suite = UUID().uuidString
        let (first, defaults) = makeState(suite: suite)
        first.maxScore = 1
        first.startMatch(mode: .onePlayer)
        first.registerPoint(for: .playerOne)

        let second = GameState(defaults: defaults, syncsToCloud: false)

        #expect(second.lifetimeStats.wins == 1)
        #expect(second.achievements.contains(.firstVictory))
        #expect(second.leaderboard.count == 1)
        defaults.removePersistentDomain(forName: suite)
    }

    @Test func preferencesPersistAfterTheDebounce() async throws {
        let suite = UUID().uuidString
        let (first, defaults) = makeState(suite: suite)
        first.visualTheme = .minimalMono
        first.difficulty = .hard
        first.maxScore = 9
        first.soundVolume = 0.25

        try await Task.sleep(for: .milliseconds(700))
        let second = GameState(defaults: defaults, syncsToCloud: false)

        #expect(second.visualTheme == .minimalMono)
        #expect(second.difficulty == .hard)
        #expect(second.maxScore == 9)
        #expect(second.soundVolume == 0.25)
        defaults.removePersistentDomain(forName: suite)
    }

    @Test func legacyEndScoreIsUsedWhenNoPreferencesExist() {
        let suite = UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(7, forKey: "endScore")

        let state = GameState(defaults: defaults, syncsToCloud: false)

        #expect(state.maxScore == 7)
        defaults.removePersistentDomain(forName: suite)
    }

    @Test func lifetimeStatisticsFromAnOlderVersionStillDecode() throws {
        // Saved by a version that stored `favoriteMode` and had no per-mode counts.
        let legacy = Data("""
        {"gamesPlayed":4,"wins":3,"losses":1,"longestRally":9,"totalHits":50,\
        "totalPowerUpsCollected":2,"totalReplaysViewed":1,"favoriteMode":"twoPlayers"}
        """.utf8)

        let stats = try JSONDecoder().decode(LifetimeStatistics.self, from: legacy)

        #expect(stats.gamesPlayed == 4)
        #expect(stats.wins == 3)
        #expect(stats.longestRally == 9)
        #expect(stats.gamesPlayedByMode.isEmpty)
        #expect(stats.favoriteMode == .onePlayer)
    }

    @Test func lifetimeStatisticsRoundTrip() throws {
        var stats = LifetimeStatistics()
        stats.gamesPlayed = 2
        stats.gamesPlayedByMode = [GameMode.twoPlayers.rawValue: 2]

        let decoded = try JSONDecoder().decode(LifetimeStatistics.self, from: JSONEncoder().encode(stats))

        #expect(decoded == stats)
        #expect(decoded.favoriteMode == .twoPlayers)
    }
}
