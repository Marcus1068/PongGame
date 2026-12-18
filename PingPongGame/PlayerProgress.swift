// PlayerProgress.swift
//
// Saved player progress.

import Foundation

/// Persisted player profile containing lifetime stats, leaderboard history, and unlocked achievements.
struct PlayerProgress: Codable, Hashable {
    var lifetimeStats: LifetimeStatistics = LifetimeStatistics()
    var leaderboard: [LeaderboardEntry] = []
    var achievements: Set<AchievementID> = []
}
