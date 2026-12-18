// LeaderboardEntry.swift
//
// One finished match in the local leaderboard.

import Foundation

/// Snapshot of a finished match that appears in the local leaderboard history.
struct LeaderboardEntry: Codable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    let mode: GameMode
    let winner: WinnerSide
    let scoreLine: String
    let longestRally: Int
    let speedBoosts: Int

    init(
        id: UUID = UUID(),
        date: Date = .now,
        mode: GameMode,
        winner: WinnerSide,
        scoreLine: String,
        longestRally: Int,
        speedBoosts: Int
    ) {
        self.id = id
        self.date = date
        self.mode = mode
        self.winner = winner
        self.scoreLine = scoreLine
        self.longestRally = longestRally
        self.speedBoosts = speedBoosts
    }

    /// One-line summary shown under the entry in the leaderboard.
    var summary: String {
        String(localized: "Score \(scoreLine)  •  Longest Rally \(longestRally)  •  Boosts \(speedBoosts)")
    }
}
