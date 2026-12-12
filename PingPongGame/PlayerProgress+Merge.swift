// PlayerProgress+Merge.swift
//
// Combines two copies of the player's progress, such as this device's and the
// one iCloud just delivered from another device, without losing either side.

import Foundation

extension PlayerProgress {
    /// Returns progress that keeps everything from both copies: every unlocked
    /// achievement, every recorded match (newest first, capped), and the higher
    /// of each lifetime total.
    func merged(with other: PlayerProgress) -> PlayerProgress {
        // The same match can appear in both copies; its id keeps it only once.
        var entriesByID: [UUID: LeaderboardEntry] = [:]
        for entry in leaderboard + other.leaderboard {
            entriesByID[entry.id] = entry
        }
        let combinedLeaderboard = entriesByID.values
            .sorted { $0.date > $1.date }
            .prefix(GameConfig.leaderboardLimit)

        return PlayerProgress(
            lifetimeStats: lifetimeStats.merged(with: other.lifetimeStats),
            leaderboard: Array(combinedLeaderboard),
            achievements: achievements.union(other.achievements)
        )
    }
}
