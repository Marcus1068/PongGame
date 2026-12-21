// GameState+Endless.swift
//
// Rules of the Endless mode: every ball the player returns against the wall
// counts, and the first miss ends the run.

import Foundation

extension GameState {
    /// Plays on after a match: another Endless run starts right away, a
    /// match goes back to the menu to pick the next mode.
    func playAgain() {
        if gameMode == .endless {
            startMatch(mode: .endless)
        } else {
            resetToMenu()
        }
    }

    /// Counts a ball the player returned in Endless.
    func registerEndlessReturn() {
        guard gameMode == .endless else { return }
        playerScore += 1
    }

    /// Records the finished run, keeps the record and tells the player.
    func finishEndlessRun() {
        let result = EndlessRunResult(returns: playerScore, previousBest: lifetimeStats.bestEndlessRun)
        lastEndlessRun = result
        lifetimeStats.bestEndlessRun = max(lifetimeStats.bestEndlessRun, result.returns)

        var message = String(localized: .endlessRunOver(result.returns))
        if result.isNewRecord {
            message += " " + String(localized: .endlessNewRecord)
        }
        showHighlight(message, duration: nil)
        announce(message)
    }
}
