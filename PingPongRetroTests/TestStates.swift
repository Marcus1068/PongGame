//
//  TestStates.swift
//  PingPongRetroTests
//
//  Shared factory for game states used by the unit tests.
//

import Foundation
@testable import PingPongRetro

@MainActor
enum TestStates {
    /// Creates a state backed by an isolated `UserDefaults` suite and no iCloud sync,
    /// so tests never touch the developer's real settings or progress.
    static func state(suite: String = UUID().uuidString) -> (state: GameState, defaults: UserDefaults) {
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (GameState(defaults: defaults, syncsToCloud: false), defaults)
    }

    /// Creates a state with a match already started in the given mode.
    static func match(
        mode: GameMode = .onePlayer,
        maxScore: Int = 3,
        duration: MatchDuration = .scoreOnly
    ) -> GameState {
        let (state, _) = state()
        state.maxScore = maxScore
        state.matchDuration = duration
        state.startMatch(mode: mode)
        return state
    }
}
