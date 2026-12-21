// GameCenterIDs.swift
//
// The identifiers of the game's achievements and leaderboards in App Store
// Connect, and the scores the saved progress puts on the leaderboards.
// docs/GameCenter.md lists every entry to create in App Store Connect.

import Foundation

enum GameCenterIDs {
    /// A value for one leaderboard.
    struct Score: Equatable {
        let leaderboardID: String
        let value: Int
    }

    /// Most returns in one Endless run.
    static let endlessLeaderboard = "pingpongretro.leaderboard.endless"
    /// Matches won against the computer.
    static let winsLeaderboard = "pingpongretro.leaderboard.wins"

    /// The Game Center identifier of an achievement. It uses the saved raw
    /// value, so it never changes.
    static func achievement(_ achievement: AchievementID) -> String {
        "pingpongretro.achievement.\(achievement.rawValue)"
    }

    /// The leaderboard scores the progress has earned so far. Empty values
    /// are left out, since they would only add a zero to the board.
    static func scores(for progress: PlayerProgress) -> [Score] {
        [
            Score(leaderboardID: endlessLeaderboard, value: progress.lifetimeStats.bestEndlessRun),
            Score(leaderboardID: winsLeaderboard, value: progress.lifetimeStats.wins)
        ]
        .filter { $0.value > 0 }
    }
}
