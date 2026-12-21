// GameState+Announcements.swift
//
// Builds the VoiceOver messages for scored points, the end of a match and
// sudden-death overtime. The game view speaks each new `announcement`.

import Foundation

extension GameState {
    /// Both scores in the same wording as the score header's VoiceOver label.
    var spokenScore: String {
        let opponent = opponentDisplayName
        let player = playerDisplayName
        return String(localized: "Score \(opponent) \(opponentScore), \(player) \(playerScore)")
    }

    /// Announces who won the point and the new score.
    func announcePoint(for side: WinnerSide) {
        let pointFor = String(localized: .pointAnnouncement(gameMode.displayName(for: side)))
        announce("\(pointFor) \(spokenScore)")
    }

    /// Announces the winner together with the final score.
    func announceMatchEnd(winner: WinnerSide) {
        let wins = String(localized: "\(gameMode.displayName(for: winner)) Wins!")
        announce("\(wins) \(spokenScore)")
    }

    /// Hands a message to VoiceOver through the game view.
    func announce(_ text: String) {
        announcement = GameAnnouncement(text: text)
    }
}
