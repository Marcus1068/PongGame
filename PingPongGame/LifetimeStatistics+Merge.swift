// LifetimeStatistics+Merge.swift
//
// Combines two copies of the lifetime totals when iCloud delivers another
// device's progress.

import Foundation

extension LifetimeStatistics {
    /// Returns the higher value of every total.
    ///
    /// Both copies usually share most of their history, so adding them would
    /// count those matches twice. Taking the higher value never loses progress
    /// from either side; matches played offline on both devices before they
    /// sync are the one case where it can undercount.
    func merged(with other: LifetimeStatistics) -> LifetimeStatistics {
        var result = LifetimeStatistics()
        result.gamesPlayed = max(gamesPlayed, other.gamesPlayed)
        result.wins = max(wins, other.wins)
        result.losses = max(losses, other.losses)
        result.longestRally = max(longestRally, other.longestRally)
        result.totalHits = max(totalHits, other.totalHits)
        result.totalPowerUpsCollected = max(totalPowerUpsCollected, other.totalPowerUpsCollected)
        result.totalReplaysViewed = max(totalReplaysViewed, other.totalReplaysViewed)
        result.bestEndlessRun = max(bestEndlessRun, other.bestEndlessRun)
        result.gamesPlayedByMode = gamesPlayedByMode.merging(other.gamesPlayedByMode, uniquingKeysWith: max)
        return result
    }
}
