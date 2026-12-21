// MatchScoring.swift
//
// Who wins a match and who stands on match point, for a score target with or
// without the two-point lead rule. Kept free of GameState so the rules can be
// tested on their own.

import Foundation

/// The scoring rules of a match played to a target score.
struct MatchScoring {
    /// Points needed to win.
    let target: Int
    /// Whether a winner also needs a lead of two points, so a match tied just
    /// below the target goes on until someone pulls two ahead.
    let requiresTwoPointLead: Bool

    /// The winner at this score, or `nil` while the match goes on.
    func winner(playerScore: Int, opponentScore: Int) -> WinnerSide? {
        if hasWon(playerScore, against: opponentScore) {
            return .playerOne
        }
        if hasWon(opponentScore, against: playerScore) {
            return .playerTwo
        }
        return nil
    }

    /// The sides that would win the match with the next point.
    ///
    /// - Parameter isSuddenDeath: Whether a timed match is in overtime, where
    ///   the next point wins for either side.
    func matchPointSides(playerScore: Int, opponentScore: Int, isSuddenDeath: Bool = false) -> Set<WinnerSide> {
        if isSuddenDeath {
            return [.playerOne, .playerTwo]
        }
        var sides: Set<WinnerSide> = []
        if winner(playerScore: playerScore + 1, opponentScore: opponentScore) == .playerOne {
            sides.insert(.playerOne)
        }
        if winner(playerScore: playerScore, opponentScore: opponentScore + 1) == .playerTwo {
            sides.insert(.playerTwo)
        }
        return sides
    }

    private func hasWon(_ score: Int, against other: Int) -> Bool {
        guard score >= target else { return false }
        return !requiresTwoPointLead || score - other >= 2
    }
}
