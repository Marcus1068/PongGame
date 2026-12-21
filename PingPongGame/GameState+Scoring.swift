// GameState+Scoring.swift
//
// Applies scored points: the target score, the optional two-point lead,
// sudden-death overtime and match-point announcements.

import Foundation

extension GameState {
    /// The rules the current match is scored by.
    var scoring: MatchScoring {
        MatchScoring(target: maxScore, requiresTwoPointLead: isWinByTwoEnabled)
    }

    /// The sides that would win the match with the next point. Always empty
    /// in Endless, where a run has no match point.
    var matchPointSides: Set<WinnerSide> {
        guard gameMode != .endless else { return [] }
        return scoring.matchPointSides(
            playerScore: playerScore,
            opponentScore: opponentScore,
            isSuddenDeath: currentMatchStats.reachedOvertime
        )
    }

    /// Applies a scored point, including sudden-death overtime and normal win checks.
    func registerPoint(for side: WinnerSide) {
        // In Endless the only way to lose the ball is to miss it, which ends the run.
        if gameMode == .endless {
            completeMatch(winner: side)
            return
        }

        switch side {
        case .playerOne:
            playerScore += 1
        case .playerTwo:
            opponentScore += 1
        }

        // Once overtime starts, the clock has already expired; the very next point
        // ends the match immediately instead of checking the normal score target.
        if currentMatchStats.reachedOvertime {
            completeMatch(winner: side)
            return
        }

        if let winner = scoring.winner(playerScore: playerScore, opponentScore: opponentScore) {
            completeMatch(winner: winner)
        } else {
            let isMatchPoint = !matchPointSides.isEmpty
            announcePoint(for: side, isMatchPoint: isMatchPoint)
            if isMatchPoint {
                showHighlight(String(localized: .matchPointHighlight))
            }
        }
    }
}
