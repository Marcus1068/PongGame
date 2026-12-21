// GameState+Progress.swift
//
// Ends a match and folds it into lifetime stats, achievements and the leaderboard.

import Foundation

extension GameState {
    /// Moves the state machine into the winner phase and triggers persistence for the finished match.
    func completeMatch(winner: WinnerSide) {
        winningSide = winner
        gamePhase = .winner(winner)
        if gameMode == .endless {
            finishEndlessRun()
        } else {
            showHighlight(String(localized: "\(gameMode.displayName(for: winner)) Wins!"), duration: nil)
            announceMatchEnd(winner: winner)
        }
        finalizeProgress(winner: winner)
        onboardingReporter?.matchDidFinish()
    }

    /// Folds the completed match into lifetime stats, achievements, and the local leaderboard.
    private func finalizeProgress(winner: WinnerSide) {
        // `matchDurationPlayed` is accumulated per live frame via `registerPlayTime`,
        // so paused time is excluded.
        lifetimeStats.gamesPlayed += 1
        lifetimeStats.totalHits += currentMatchStats.totalHits
        lifetimeStats.longestRally = max(lifetimeStats.longestRally, currentMatchStats.longestRally)
        lifetimeStats.gamesPlayedByMode[gameMode.rawValue, default: 0] += 1

        // Wins, losses, and victory achievements only count against the computer.
        // In local multiplayer "Player 1" is not necessarily the profile owner, so
        // those matches would otherwise inflate wins and record Player 2 wins as losses.
        if gameMode == .onePlayer {
            if winner == .playerOne {
                lifetimeStats.wins += 1
                unlock(.firstVictory)
                if !isSpeedBoostEnabled && enabledPowerUps.isEmpty {
                    unlock(.tactician)
                }
            } else {
                lifetimeStats.losses += 1
            }
        }

        if currentMatchStats.longestRally >= 12 {
            unlock(.longRally)
        }
        if currentMatchStats.speedBoostsTriggered >= 3 {
            unlock(.speedJunkie)
        }
        if currentMatchStats.reachedOvertime {
            unlock(.marathon)
        }

        // Endless runs stay out of the match history: older app versions on
        // other devices can't read the mode and would drop the synced progress.
        guard gameMode != .endless else {
            persistProgress()
            return
        }

        let entry = LeaderboardEntry(
            mode: gameMode,
            winner: winner,
            scoreLine: "\(playerScore)-\(opponentScore)",
            longestRally: currentMatchStats.longestRally,
            speedBoosts: currentMatchStats.speedBoostsTriggered
        )
        leaderboard.insert(entry, at: 0)
        // Keep only the most recent/highest-priority local history entries.
        leaderboard = Array(leaderboard.prefix(GameConfig.leaderboardLimit))
        persistProgress()
    }

    func unlock(_ achievement: AchievementID) {
        achievements.insert(achievement)
    }
}
