// MatchStatistics.swift
//
// Statistics for the current match.

import Foundation

/// Statistics gathered during a single match and reset whenever a new game starts.
struct MatchStatistics: Codable, Hashable {
    var longestRally: Int = 0
    var totalHits: Int = 0
    var speedBoostsTriggered: Int = 0
    var powerUpsCollected: Int = 0
    var lastPowerUpsCollected: Set<PowerUpType> = []
    var replayCount: Int = 0
    var matchStartDate: Date = .now
    var matchDurationPlayed: TimeInterval = 0
    var reachedOvertime: Bool = false
}
